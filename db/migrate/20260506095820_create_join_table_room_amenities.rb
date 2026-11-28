class CreateJoinTableRoomAmenities < ActiveRecord::Migration[8.1]
  def change
    create_join_table :rooms, :amenities do |t|
      # t.index [:room_id, :amenity_id]
      # t.index [:amenity_id, :room_id]
    end
  end
end
