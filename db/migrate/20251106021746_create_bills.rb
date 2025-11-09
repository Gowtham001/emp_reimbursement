class CreateBills < ActiveRecord::Migration[8.1]
  def change
    create_table :bills do |t|
      t.decimal :amount, precision: 8, scale: 2, null: false
      t.integer :category, null: false
      t.integer :status, null: false, default: 0
      t.timestamp :approved_at
      t.references :user, null: false, foreign_key: true
      t.timestamps
    end
  end
end
