require "action_controller/expose"

RSpec.describe ActionController::Expose do
  it "exposes a private method defined inline with def" do
    controller_class = Class.new(ActionController::Base) do
      private

      expose def task
        @task ||= "found"
      end
    end

    expect(controller_class.new.send(:task)).to eq("found")
    expect(controller_class._helper_methods).to include(:task)
  end
end
