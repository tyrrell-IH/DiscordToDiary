class User < ApplicationRecord
  has_many :diaries, -> { order(date: :asc) }, dependent: :destroy

  enum :default_visibility, { unconfigured: 0, everyone: 1, members_only: 2, only_me: 3 }

  scope :with_public_diaries, -> {
    where(id: Diary.where(visibility: :everyone).select(:user_id))
  }

  scope :with_diaries_visible_to, ->(user) {
    visible_diaries =
      Diary.where(visibility: [ :everyone, :members_only ])
           .or(Diary.where(user_id: user.id))

    where(id: visible_diaries.select(:user_id))
  }

  validates :discord_user_name, presence: true
  validates :discord_user_id, presence: true, uniqueness: true
  validates :default_visibility, presence: true

  def self.sync_with_discord(auth_info)
    user = User.find_or_initialize_by(discord_user_id: auth_info.uid)
    user.update!(
      discord_user_name: auth_info.info.name,
      discord_global_name: auth_info.extra.raw_info.global_name,
      avatar_url: auth_info.info.image
    )
    user
  end

  def display_name
    discord_global_name || discord_user_name
  end
end
