require "test_helper"

class DashboardsControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    # On utilise root_url car nous avons défini cette page comme accueil
    get root_url
    assert_response :success
  end
end