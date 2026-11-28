# Demo accounts are intentionally local-only examples. Change passwords before
# exposing any seeded environment to the internet.
admin = User.find_or_initialize_by(email: "admin@staywise.test")
admin.password = "ChangeMe123!" if admin.new_record?
admin.role = :admin
admin.save!

guest = User.find_or_initialize_by(email: "guest@staywise.test")
guest.password = "ChangeMe123!" if guest.new_record?
guest.role = :user
guest.save!

amenities = [ "WiFi", "Television", "Air conditioning", "Mini bar", "Room service", "Ocean view" ].index_with do |name|
  Amenity.find_or_create_by!(name: name)
end

properties = [
  { name: "The Juniper House", location: "New York, NY", description: "A quietly considered city retreat close to galleries, neighborhood restaurants, and the best of Manhattan.", stars: 5 },
  { name: "Casa Maré", location: "Miami, FL", description: "A sunlit coastal hideaway with a slower rhythm, warm service, and the ocean just beyond the palms.", stars: 4 },
  { name: "Pine & Peak Lodge", location: "Denver, CO", description: "A welcoming mountain base for crisp mornings, trail days, and evenings spent by the fire.", stars: 3 }
]

rooms = [
  [ "The Juniper House", "The Juniper Suite", 299.00, 2, [ "WiFi", "Television", "Air conditioning", "Mini bar", "Room service" ] ],
  [ "The Juniper House", "Corner King", 189.00, 2, [ "WiFi", "Television", "Air conditioning" ] ],
  [ "Casa Maré", "Ocean Terrace Suite", 359.00, 4, [ "WiFi", "Television", "Air conditioning", "Mini bar", "Ocean view" ] ],
  [ "Casa Maré", "Palm Garden Room", 229.00, 2, [ "WiFi", "Television", "Air conditioning", "Ocean view" ] ],
  [ "Pine & Peak Lodge", "Aspen Cabin", 179.00, 3, [ "WiFi", "Television", "Room service" ] ]
]

property_records = properties.to_h do |attributes|
  [ attributes.fetch(:name), Hotel.find_or_create_by!(name: attributes.fetch(:name)) { |hotel| hotel.assign_attributes(attributes.merge(user: admin)) } ]
end

rooms.each do |hotel_name, name, price, capacity, amenity_names|
  room = property_records.fetch(hotel_name).rooms.find_or_create_by!(name: name) do |record|
    record.price = price
    record.capacity = capacity
    record.available = true
  end
  room.amenities = amenity_names.map { |amenity_name| amenities.fetch(amenity_name) }
end

puts "Seeded #{User.count} accounts, #{Hotel.count} properties, #{Room.count} rooms, and #{Amenity.count} amenities."
