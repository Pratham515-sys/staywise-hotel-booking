class CreateHotels < ActiveRecord::Migration[8.1]
  def change
    create_table :hotels do |t|
      t.string :name
      t.string :location
      t.text :description
      t.integer :stars
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end
  end
end
