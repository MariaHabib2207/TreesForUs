# == Schema Information
#
# Table name: families
#
#  id                      :integer          not null, primary key
#  deleted_at              :datetime
#  name                    :string
#  public_share_enabled    :boolean          default(FALSE), not null
#  public_share_expires_at :datetime
#  public_share_token      :string
#  created_at              :datetime         not null
#  updated_at              :datetime         not null
#  public_share_root_id    :integer
#
# Indexes
#
#  index_families_on_deleted_at          (deleted_at)
#  index_families_on_public_share_token  (public_share_token) UNIQUE
#
class Family < ApplicationRecord
  has_many :family_memberships, dependent: :destroy
  has_many :users, through: :family_memberships
  acts_as_paranoid

  def self.ransackable_attributes(auth_object = nil)
    %w[id name created_at updated_at]
  end

  def friend_family?
      family_memberships.exists? &&
        family_memberships.all? { |m| m.friend? }
  end

  def self.ransackable_associations(auth_object = nil)
      %w[users family_memberships]
  end

  def enable_public_share!(root_user, expires_at: nil)
    update!(public_share_enabled: true,
            public_share_token: public_share_token.presence || SecureRandom.urlsafe_base64(24),
            public_share_root_id: root_user.id,
            public_share_expires_at: expires_at)
  end

  def disable_public_share!      = update!(public_share_enabled: false)
  def rotate_public_share_token! = update!(public_share_token: SecureRandom.urlsafe_base64(24))

  def public_share_active?
    public_share_enabled? && (public_share_expires_at.nil? || public_share_expires_at.future?)
  end
end
