class Api::V1::LoansController < ApplicationController
  before_action :set_loan, only: [:show, :return]
  before_action :set_borrower, only: [:create, :return]
  before_action :set_book, only: [:create, :return]

  def index
    @loans = Loan.all
    render json: @loans
  end

  def show
    render json: @loan
  end

  def create
    @loan = Loan.new(loan_params)

    # Ensure borrower exists (set_borrower already handles not-found)
    # Check if book is available (set_book sets @book or returned 404)
    book = @book
    if book.nil?
      return
    end

    if book.stock <= 0
      render json: { error: 'Book is not available' }, status: :unprocessable_entity
      return
    end

    # Check if borrower has active loans
    if Loan.exists?(borrower_id: loan_params[:borrower_id], status: 'active')
      render json: { error: 'Borrower already has an active loan' }, status: :unprocessable_entity
      return
    end

    Loan.transaction do
      if @loan.save
        # Decrease book stock
        book.decrement!(:stock)
        render json: @loan, status: :created
      else
        render json: @loan.errors, status: :unprocessable_entity
      end
    end
  end

  # Add return action
  def return
    # ensure loan belongs to the borrower (if borrower param supplied)
    if @borrower && @loan.borrower_id != @borrower.id
      render json: { error: 'Loan does not belong to this borrower' }, status: :forbidden
      return
    end

    # ensure book param (if supplied) matches the loan's book
    if @book && @loan.book_id != @book.id
      render json: { error: 'Book does not match this loan' }, status: :unprocessable_entity
      return
    end

    @loan.with_lock do
      if @loan.returned_at.present? || @loan.status == 'returned'
        render json: { error: 'Loan already returned' }, status: :unprocessable_entity
        return
      end

      status = if Time.current > @loan.return_deadline
                'returned_late'
              else
                'returned_on_time'
              end

      if @loan.update(returned_at: Time.current, status: status)
        @book ||= @loan.book
        @book.increment!(:stock)
        render json: @loan
      else
        render json: @loan.errors, status: :unprocessable_entity
      end
    end
  end

  private

  def set_loan
    @loan = Loan.find(params[:id])
  end

  def set_borrower
    borrower_id = params.dig(:loan, :borrower_id) || params[:borrower_id] || (@loan&.borrower_id)
    @borrower = Borrower.find_by(id: borrower_id)
    unless @borrower
      render json: { error: 'Borrower not found' }, status: :not_found
    end
  end

  def set_book
    book_id = params.dig(:loan, :book_id) || params[:book_id] || (@loan&.book_id)
    @book = Book.find_by(id: book_id)
    unless @book
      render json: { error: 'Book not found' }, status: :not_found
    end
  end

  def loan_params
    params.require(:loan).permit(:book_id, :borrower_id, :return_deadline)
  end
end