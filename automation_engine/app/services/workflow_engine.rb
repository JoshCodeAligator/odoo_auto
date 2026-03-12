class WorkflowEngine
  def self.process(event)
    workflows = Workflow.for_event(event)

    workflows.each do |workflow|
      if condition_met?(workflow, event)
        execute_actions(workflow.actions, event)
      end
    end
  end

  private

  def self.condition_met?(workflow, event)
    condition = workflow.condition
    return true if condition.blank?

    payload = event.payload

    # Check amount_gt condition
    if condition["amount_gt"].present?
      return false if payload["amount"].to_f <= condition["amount_gt"].to_f
    end

    # Check amount_lt condition
    if condition["amount_lt"].present?
      return false if payload["amount"].to_f >= condition["amount_lt"].to_f
    end

    # Check status condition
    if condition["status"].present?
      return false if payload["status"] != condition["status"]
    end

    true
  end

  def self.execute_actions(actions, event)
    actions.each do |action|
      ActionExecutor.run(action, event)
    end
  end
end
