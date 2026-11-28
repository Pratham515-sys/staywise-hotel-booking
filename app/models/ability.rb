# frozen_string_literal: true

class Ability
  include CanCan::Ability

  def initialize(user)
    user ||= User.new

    if user.admin?
      can :manage, :all
    else
      can :read, Hotel
      can :read, Room
      can :create, Booking
      can :read, Booking, user_id: user.id
      can :destroy, Booking, user_id: user.id
    end
  end
end
