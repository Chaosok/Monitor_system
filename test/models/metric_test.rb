require "test_helper"

class MetricTest < ActiveSupport::TestCase
  test "ne doit pas enregistrer un CPU supérieur à 100" do
    metric = Metric.new(cpu_usage: 150, ram_usage: 50)
    assert_not metric.save, "A pu enregistrer une métrique avec CPU > 100"
  end

  test "ne doit pas enregistrer un CPU négatif" do
    metric = Metric.new(cpu_usage: -5, ram_usage: 50)
    assert_not metric.save, "A pu enregistrer une métrique avec CPU négatif"
  end
end