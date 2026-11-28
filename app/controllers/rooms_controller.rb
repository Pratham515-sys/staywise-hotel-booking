class RoomsController < ApplicationController
  before_action :authenticate_user!, except: [ :show ]
  before_action :set_hotel
  before_action :set_room, only: [ :show, :edit, :update, :destroy ]
  load_and_authorize_resource through: :hotel

  def show; end

  def new
    @room = @hotel.rooms.build
  end

  def create
    @room = @hotel.rooms.build(room_params)
    if @room.save
      redirect_to hotel_room_path(@hotel, @room), notice: "Room created successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @room.update(room_params)
      redirect_to hotel_room_path(@hotel, @room), notice: "Room updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @room.destroy
      redirect_to @hotel, notice: "Room deleted."
    else
      redirect_to @hotel, alert: @room.errors.full_messages.to_sentence
    end
  end

  private

  def set_hotel
    @hotel = Hotel.find(params[:hotel_id])
  end

  def set_room
    @room = @hotel.rooms.find(params[:id])
  end

  def room_params
    params.require(:room).permit(:name, :price, :capacity, :available, amenity_ids: [])
  end
end
