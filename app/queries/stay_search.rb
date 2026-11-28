# Encapsulates public hotel search input and the SQL relation used by search pages.
class StaySearch
  attr_reader :destination, :stars, :check_in, :check_out, :guests, :error

  def initialize(params)
    @raw_check_in_present = params[:check_in].present?
    @raw_check_out_present = params[:check_out].present?
    @raw_guests_present = params[:guests].present?
    @raw_stars_present = params[:stars].present?
    @destination = params[:q].to_s.strip
    @stars = parse_integer(params[:stars])
    @check_in = parse_date(params[:check_in])
    @check_out = parse_date(params[:check_out])
    @guests = parse_integer(params[:guests])
    @error = validate_search
  end

  def dates_selected?
    check_in.present? || check_out.present? || raw_date_parameters_present?
  end

  def filters_selected?
    destination.present? || stars.present? || dates_selected? || guests.present?
  end

  def availability_selected?
    dates_selected? || guests.present?
  end

  def booking_params
    { check_in: check_in, check_out: check_out, guests: guests }.compact
  end

  def hotels(relation = Hotel.all)
    return relation.none if error.present?

    relation = relation.where("hotels.name LIKE :query OR hotels.location LIKE :query", query: "%#{Hotel.sanitize_sql_like(destination)}%") if destination.present?
    relation = relation.where(stars: stars) if stars && (1..5).cover?(stars)
    relation = relation.where(id: rooms.select(:hotel_id)) if guests.present? || dates_selected?
    relation
  end

  def rooms(relation = Room.all)
    relation = relation.where(available: true)
    relation = relation.where("capacity >= ?", guests) if guests
    return relation.none if error.present?
    return relation unless dates_selected?

    conflicts = Booking.where.not(status: "cancelled")
      .where("check_in < ? AND check_out > ?", check_out, check_in)
      .select(:room_id)
    relation.where.not(id: conflicts)
  end

  private

  def parse_integer(value)
    Integer(value.to_s, 10) if value.present?
  rescue ArgumentError, TypeError
    nil
  end

  def parse_date(value)
    Date.iso8601(value) if value.present?
  rescue ArgumentError, TypeError
    nil
  end

  def validate_search
    return "Choose both check-in and check-out dates." if raw_date_parameters_present? && (check_in.nil? || check_out.nil?)
    return "Check-in cannot be in the past." if check_in && check_in < Date.current
    return "Check-out must be after check-in." if check_in && check_out && check_out <= check_in
    return "Choose between 1 and 12 guests." if raw_guests_parameter_present? && (!guests || !(1..12).cover?(guests))
    return "Choose a hotel rating from 1 to 5." if raw_stars_parameter_present? && (!stars || !(1..5).cover?(stars))

    nil
  end

  def raw_date_parameters_present?
    @raw_check_in_present || @raw_check_out_present
  end

  def raw_guests_parameter_present?
    @raw_guests_present
  end

  def raw_stars_parameter_present?
    @raw_stars_present
  end
end
