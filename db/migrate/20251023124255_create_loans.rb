class CreateLoans < ActiveRecord::Migration[8.0]
  def change
    create_table :loans do |t|
      t.references :book, null: false, foreign_key: { on_delete: :cascade }
      t.references :borrower, null: false, foreign_key: { on_delete: :cascade }
      t.datetime :borrowed_at, null: false, default: -> { 'CURRENT_TIMESTAMP' }
      t.datetime :return_deadline, null: false
      t.datetime :returned_at
      t.string :status, null: false, default: 'active'

      t.timestamps
    end

    add_index :loans, :status
    add_index :loans, [:borrower_id, :status]
  end
end