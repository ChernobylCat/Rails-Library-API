class Borrower < ApplicationRecord
  validates :id_card_number, presence: true, uniqueness: true
  validates :name, presence: true
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }

  has_many :loans
end