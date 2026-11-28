class AddBookingIntegrityConstraints < ActiveRecord::Migration[8.1]
  def change
    change_column_default :rooms, :available, from: nil, to: true
    change_column_null :rooms, :available, false, true

    change_column_default :bookings, :status, from: nil, to: "pending"
    change_column_null :bookings, :status, false, "pending"

    add_index :bookings, %i[room_id check_in check_out status], name: "index_bookings_for_availability"
    add_index :amenities, :name, unique: true
    add_index :amenities_rooms, %i[room_id amenity_id], unique: true

    add_check_constraint :bookings, "check_out > check_in", name: "bookings_check_out_after_check_in"
    add_check_constraint :bookings, "status IN ('pending', 'confirmed', 'cancelled')", name: "bookings_valid_status"
    add_check_constraint :rooms, "price > 0", name: "rooms_positive_price"
    add_check_constraint :rooms, "capacity > 0", name: "rooms_positive_capacity"
    add_check_constraint :hotels, "stars BETWEEN 1 AND 5", name: "hotels_valid_stars"
  end
end
