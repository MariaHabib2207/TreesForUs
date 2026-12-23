class AddPublicShareToFamilies < ActiveRecord::Migration[8.0]
  def change
    add_column :families, :public_share_token, :string
    add_column :families, :public_share_enabled, :boolean, default: false, null: false
    add_column :families, :public_share_root_id, :integer   # whose tree is the starting point
    add_column :families, :public_share_expires_at, :datetime # optional expiry
    add_index  :families, :public_share_token, unique: true
  end
end
