books = Book.create!([
  { title: 'Ruby Programming', isbn: '9780123456789', stock: 5 },
  { title: 'Rails Guide', isbn: '9780123456790', stock: 3 }
])

borrowers = Borrower.create!([
  { id_card_number: 'ID123456', name: 'John Doe', email: 'john@example.com' },
  { id_card_number: 'ID789012', name: 'Jane Smith', email: 'jane@example.com' }
])

Loan.create!([
  {
    book_id: books.first.id,
    borrower_id: borrowers.first.id,
    borrowed_at: Time.current,
    return_deadline: 7.days.from_now,
    status: 'active'
  },
  {
    book_id: books.last.id,
    borrower_id: borrowers.last.id,
    borrowed_at: Time.current,
    return_deadline: 14.days.from_now,
    status: 'active'
  }
])