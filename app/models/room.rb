class Room < ApplicationRecord
  belongs_to :hotel
  has_many :bookings, dependent: :destroy
  has_and_belongs_to_many :amenities

  validates :name, :price, :capacity, presence: true
  validates :price, numericality: { greater_than: 0 }
  validates :capacity, numericality: { greater_than: 0 }

  before_destroy :prevent_deletion_with_bookings, prepend: true

  private

  def prevent_deletion_with_bookings
    return unless bookings.exists?

    errors.add(:base, "A room with reservation history cannot be deleted")
    throw :abort
  end
end
