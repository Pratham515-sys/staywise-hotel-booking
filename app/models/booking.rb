class Booking < ApplicationRecord
  STATUSES = %w[pending confirmed cancelled].freeze

  belongs_to :user
  belongs_to :room

  validates :check_in, :check_out, :status, presence: true
  validates :guests, numericality: { only_integer: true, in: 1..12 }
  validates :status, inclusion: { in: STATUSES }
  validate :dates_are_valid, on: :create
  validate :guest_count_fits_room
  validate :room_is_available_for_dates, if: -> { status != "cancelled" && (new_record? || will_save_change_to_check_in? || will_save_change_to_check_out? || will_save_change_to_room_id? || will_save_change_to_status?) }

  before_validation :set_total_price, if: -> { check_in.present? && check_out.present? && room.present? && (new_record? || will_save_change_to_check_in? || will_save_change_to_check_out? || will_save_change_to_room_id?) }

  private

  def dates_are_valid
    return unless check_in && check_out

    errors.add(:check_in, "cannot be in the past") if check_in < Date.current
    errors.add(:check_out, "must be after check-in") if check_out <= check_in
  end

  def guest_count_fits_room
    return unless room && guests.present?
    return if guests <= room.capacity

    errors.add(:guests, "cannot exceed this room's capacity of #{room.capacity}")
  end

  def room_is_available_for_dates
    return unless room && check_in && check_out && check_out > check_in
    overlapping_booking = room.bookings.where.not(status: "cancelled")
      .where("check_in < ? AND check_out > ?", check_out, check_in)
      .where.not(id: id).exists?
    errors.add(:base, "This room is not available for the selected dates") unless room.available? && !overlapping_booking
  end

  def set_total_price
    nights = (check_out - check_in).to_i
    self.total_price = nights * room.price
  rescue TypeError, NoMethodError
    # Leave the value unset while an incomplete form is being validated.
  end
end
