class Admin::DashboardController < ApplicationController
  before_action :authenticate_user!
  authorize_resource class: false

  def index
    @hotels_count = Hotel.count
    @rooms_count = Room.count
    @bookings_count = Booking.count
    @users_count = User.count
    @bookings = Booking.includes(:user, room: :hotel).order(created_at: :desc)
  end
end
