require 'csv'

class DashboardsController < ApplicationController
  def index
    @metrics = Metric.order(created_at: :desc).limit(100)

    respond_to do |format|
      format.html
      format.json { render json: @metrics.reverse }
      format.csv { send_data to_csv(@metrics), filename: "metrics-#{Date.today}.csv" }
    end
  end

  private

  def to_csv(metrics)
    CSV.generate(headers: true) do |csv|
      csv << ["ID", "Hostname", "CPU %", "RAM %", "Date"]
      metrics.each do |m|
        csv << [m.id, m.hostname, m.cpu_usage, m.ram_usage, m.created_at]
      end
    end
  end
end