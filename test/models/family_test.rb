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
require "test_helper"

class FamilyTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end
