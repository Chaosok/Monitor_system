class CreateMetrics < ActiveRecord::Migration[8.1]
  def change
    create_table :metrics do |t|
      t.float :cpu_usage
      t.float :ram_usage

      t.timestamps
    end
  end
end
