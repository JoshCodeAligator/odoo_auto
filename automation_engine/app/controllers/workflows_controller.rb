class WorkflowsController < ApplicationController
  def create
    workflow = Workflow.create!(workflow_params)
    render json: workflow, status: :created
  rescue ActiveRecord::RecordInvalid => e
    render json: { error: e.message }, status: :unprocessable_entity
  end

  def index
    workflows = Workflow.all
    render json: workflows
  end

  def show
    workflow = Workflow.find(params[:id])
    render json: workflow
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Workflow not found" }, status: :not_found
  end

  def update
    workflow = Workflow.find(params[:id])
    workflow.update!(workflow_params)
    render json: workflow
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Workflow not found" }, status: :not_found
  rescue ActiveRecord::RecordInvalid => e
    render json: { error: e.message }, status: :unprocessable_entity
  end

  def destroy
    workflow = Workflow.find(params[:id])
    workflow.destroy
    render json: { message: "Workflow deleted" }
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Workflow not found" }, status: :not_found
  end

  private

  def workflow_params
    params.require(:workflow).permit(:trigger, condition: {}, actions: [])
  end
end
