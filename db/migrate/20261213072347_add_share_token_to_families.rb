class AddShareTokenToFamilies < ActiveRecord::Migration[8.0]
  def change
    add_column :families, :share_token, :string
    add_column :families, :share_enabled, :boolean, default: false, null: false
    add_index :families, :share_token, unique: true
  end
end
