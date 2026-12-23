class FamilySharesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_family

  def create
    root = FamilyTreeBuilder.new(@family).root_for(current_user)
    @family.enable_public_share!(root || current_user)
    redirect_back fallback_location: authenticated_root_path(family_id: @family.id), notice: "Public link created"
  end

  def update   # reset link
    @family.rotate_public_share_token!
    redirect_back fallback_location: authenticated_root_path(family_id: @family.id), notice: "Link reset"
  end

  def destroy  # stop sharing
    @family.disable_public_share!
    redirect_back fallback_location: authenticated_root_path(family_id: @family.id), notice: "Sharing turned off"
  end

  private

  def set_family
    @family = current_user.families.find(params[:family_id])
  end
end
