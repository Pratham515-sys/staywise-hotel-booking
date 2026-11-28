class HotelsController < ApplicationController
  before_action :authenticate_user!, except: [ :index, :show ]
  before_action :set_hotel, only: [ :show, :edit, :update, :destroy ]
  load_and_authorize_resource

  def index
    @hotels = Hotel.includes(:rooms).order(:name)
    @hotels = @hotels.where("name LIKE :query OR location LIKE :query", query: "%#{Hotel.sanitize_sql_like(params[:q].to_s.strip)}%") if params[:q].present?
    @hotels = @hotels.where(stars: params[:stars]) if params[:stars].present? && (1..5).cover?(params[:stars].to_i)
  end

  def show
    @rooms = @hotel.rooms.includes(:amenities).order(:price)
  end

  def new
    @hotel = Hotel.new
  end

  def create
    @hotel = current_user.hotels.build(hotel_params)
    if @hotel.save
      redirect_to @hotel, notice: "Hotel created successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @hotel.update(hotel_params)
      redirect_to @hotel, notice: "Hotel updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @hotel.destroy
      redirect_to hotels_path, notice: "Property deleted."
    else
      redirect_to @hotel, alert: @hotel.errors.full_messages.to_sentence
    end
  end

  private

  def set_hotel
    @hotel = Hotel.find(params[:id])
  end

  def hotel_params
    params.require(:hotel).permit(:name, :location, :description, :stars)
  end
end
