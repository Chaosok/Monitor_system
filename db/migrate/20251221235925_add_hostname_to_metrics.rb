class AddHostnameToMetrics < ActiveRecord::Migration[8.1]
  def change
    add_column :metrics, :hostname, :string
  end
end
