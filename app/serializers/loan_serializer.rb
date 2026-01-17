class LoanSerializer < ActiveModel::Serializer
  attributes :id, :book_id, :borrower_id, :borrowed_at, :return_deadline, :returned_at

  belongs_to :book
  belongs_to :borrower
end