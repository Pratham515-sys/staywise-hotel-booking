# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_05_06_100100) do
  create_table "amenities", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name"
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_amenities_on_name", unique: true
  end

  create_table "amenities_rooms", id: false, force: :cascade do |t|
    t.integer "amenity_id", null: false
    t.integer "room_id", null: false
    t.index ["room_id", "amenity_id"], name: "index_amenities_rooms_on_room_id_and_amenity_id", unique: true
  end

  create_table "bookings", force: :cascade do |t|
    t.date "check_in"
    t.date "check_out"
    t.datetime "created_at", null: false
    t.integer "guests", default: 1, null: false
    t.integer "room_id", null: false
    t.string "status", default: "pending", null: false
    t.decimal "total_price"
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["room_id", "check_in", "check_out", "status"], name: "index_bookings_for_availability"
    t.index ["room_id"], name: "index_bookings_on_room_id"
    t.index ["user_id"], name: "index_bookings_on_user_id"
    t.check_constraint "check_out > check_in", name: "bookings_check_out_after_check_in"
    t.check_constraint "guests <= 12", name: "bookings_maximum_guest_count"
    t.check_constraint "guests > 0", name: "bookings_positive_guest_count"
    t.check_constraint "status IN ('pending', 'confirmed', 'cancelled')", name: "bookings_valid_status"
  end

  create_table "hotels", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.string "location"
    t.string "name"
    t.integer "stars"
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["user_id"], name: "index_hotels_on_user_id"
    t.check_constraint "stars BETWEEN 1 AND 5", name: "hotels_valid_stars"
  end

  create_table "rooms", force: :cascade do |t|
    t.boolean "available", default: true, null: false
    t.integer "capacity"
    t.datetime "created_at", null: false
    t.integer "hotel_id", null: false
    t.string "name"
    t.decimal "price"
    t.datetime "updated_at", null: false
    t.index ["hotel_id"], name: "index_rooms_on_hotel_id"
    t.check_constraint "capacity > 0", name: "rooms_positive_capacity"
    t.check_constraint "price > 0", name: "rooms_positive_price"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.integer "role", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "bookings", "rooms"
  add_foreign_key "bookings", "users"
  add_foreign_key "hotels", "users"
  add_foreign_key "rooms", "hotels"
end
