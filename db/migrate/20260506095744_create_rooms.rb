class CreateRooms < ActiveRecord::Migration[8.1]
  def change
    create_table :rooms do |t|
      t.references :hotel, null: false, foreign_key: true
      t.string :name
      t.decimal :price
      t.integer :capacity
      t.boolean :available

      t.timestamps
    end
  end
end
