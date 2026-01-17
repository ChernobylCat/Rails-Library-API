class Book < ApplicationRecord
  validates :title, presence: true
  validates :isbn, presence: true, uniqueness: true
  validates :stock, numericality: { greater_than_or_equal_to: 0 }

  has_many :loans
end