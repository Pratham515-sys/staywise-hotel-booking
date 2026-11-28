class AddGuestCountToBookings < ActiveRecord::Migration[8.1]
  def change
    add_column :bookings, :guests, :integer, default: 1, null: false
    add_check_constraint :bookings, "guests > 0", name: "bookings_positive_guest_count"
  end
end
