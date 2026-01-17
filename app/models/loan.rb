class Loan < ApplicationRecord
  belongs_to :book
  belongs_to :borrower

  # Validations
  validates :book_id, presence: true
  validates :borrower_id, presence: true
  validates :return_deadline, presence: true
  validates :status, presence: true, inclusion: { in: %w[active returned_on_time returned_late] }

  # Custom validations
  validate :return_deadline_cannot_exceed_30_days
  validate :one_active_loan_per_borrower, on: :create

  # Scopes
  scope :overdue, -> { where('return_deadline < ? AND status = ?', Time.current, 'active') }
  scope :returned_late, -> { where(status: 'returned_late') }
  scope :returned_on_time, -> { where(status: 'returned_on_time') }

  def overdue?
    return_deadline < Time.current && status == 'active'
  end

  private

  def return_deadline_cannot_exceed_30_days
    if return_deadline.present?
    if return_deadline < Time.current
      errors.add(:return_deadline, "cannot be in the past")
    elsif return_deadline > 30.days.from_now
      errors.add(:return_deadline, "cannot exceed 30 days from now")
    end
  end

  end

  def one_active_loan_per_borrower
    if Loan.exists?(borrower_id: borrower_id, status: 'active')
      errors.add(:base, 'Borrower already has an active loan')
    end
  end
end