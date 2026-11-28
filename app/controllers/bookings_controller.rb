class BookingsController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin!, only: :update_status
  before_action :set_booking, only: [ :show, :destroy, :update_status ]

  def index
    @bookings = current_user.admin? ? Booking.all.includes(:user, room: :hotel) : current_user.bookings.includes(room: :hotel)
  end

  def show; end

  def new
    @room = Room.find(params[:room_id])
    return redirect_to hotel_path(@room.hotel), alert: "This room is not currently available." unless @room.available?

    stay_search = StaySearch.new(params)
    @booking = Booking.new(room: @room, check_in: stay_search.check_in, check_out: stay_search.check_out, guests: stay_search.guests || 1)
  end

  def create
    @booking = current_user.bookings.build(booking_params)
    @booking.status = "pending"
    if @booking.save
      redirect_to booking_path(@booking), notice: "Your reservation request has been received."
    else
      @room = @booking.room
      render :new, status: :unprocessable_entity
    end
  end

  def update_status
    unless Booking::STATUSES.include?(params[:status])
      return redirect_to bookings_path, alert: "Choose a valid booking status."
    end
    unless @booking.update(status: params[:status])
      return redirect_to bookings_path, alert: @booking.errors.full_messages.to_sentence
    end
    respond_to do |format|
      format.turbo_stream {
        render turbo_stream: turbo_stream.replace(
          "booking_status_#{@booking.id}",
          partial: "bookings/status",
          locals: { booking: @booking, admin: true }
        )
      }
      format.html { redirect_to bookings_path, notice: "Status updated to #{@booking.status}." }
    end
  end

  def destroy
    @booking.update!(status: "cancelled")
    respond_to do |format|
      format.turbo_stream { render turbo_stream: turbo_stream.remove("booking_#{@booking.id}") }
      format.html { redirect_to bookings_path, notice: "Booking cancelled." }
    end
  end

  private

  def set_booking
    @booking = current_user.admin? ? Booking.find(params[:id]) : current_user.bookings.find(params[:id])
  end

  def require_admin!
    redirect_to bookings_path, alert: "Administrator access is required." unless current_user.admin?
  end

  def booking_params
    params.require(:booking).permit(:room_id, :check_in, :check_out, :guests)
  end
end
