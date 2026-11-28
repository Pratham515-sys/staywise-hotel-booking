class LimitBookingGuestCount < ActiveRecord::Migration[8.1]
  def change
    add_check_constraint :bookings, "guests <= 12", name: "bookings_maximum_guest_count"
  end
end
