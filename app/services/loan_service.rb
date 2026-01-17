class LoanService
  def initialize(loan)
    @loan = loan
  end

  def borrow_book
    return "Book is not available" unless book_available?
    return "Borrower not found" unless borrower_exists?

    @loan.save
  end

  def return_book
    return "Loan not found" unless loan_exists?

    @loan.update(returned_at: Time.current)
  end

  private

  def book_available?
    book = Book.find(@loan.book_id)
    book.stock > 0
  end

  def borrower_exists?
    Borrower.exists?(@loan.borrower_id)
  end

  def loan_exists?
    @loan.persisted?
  end
end