namespace :langgraphrb_rails do
  desc "Install LangGraphRB Rails integration"
  task :install => :environment do
    system("rails generate langgraph_rb:install")
  end
  
  desc "Create a new LangGraphRB graph"
  task :create_graph, [:name] => :environment do |t, args|
    name = args[:name]
    if name.blank?
      puts "Error: Graph name is required"
      puts "Usage: rake langgraphrb_rails:create_graph[name]"
    else
      system("rails generate langgraph_rb:graph #{name}")
    end
  end
  
  desc "Create a new LangGraphRB controller"
  task :create_controller, [:name] => :environment do |t, args|
    name = args[:name]
    if name.blank?
      puts "Error: Controller name is required"
      puts "Usage: rake langgraphrb_rails:create_controller[name]"
    else
      system("rails generate langgraph_rb:controller #{name}")
    end
  end
  
  desc "Create a new LangGraphRB model for state persistence"
  task :create_model, [:name] => :environment do |t, args|
    name = args[:name]
    if name.blank?
      puts "Error: Model name is required"
      puts "Usage: rake langgraphrb_rails:create_model[name]"
    else
      system("rails generate langgraph_rb:model #{name} thread_id:string state:json")
    end
  end
  
  desc "Clean up expired LangGraphRB states"
  task :cleanup => :environment do
    if defined?(GraphState)
      puts "Cleaning up expired LangGraphRB states..."
      store = LanggraphrbRails::Stores::ActiveRecordStore.new(model: GraphState)
      store.cleanup_expired
      puts "Cleanup complete"
    else
      puts "GraphState model not found. Skipping cleanup."
    end
  end
  
  desc "List all available LangGraphRB Rails tasks"
  task :help do
    puts "Available LangGraphRB Rails tasks:"
    puts "  rake langgraphrb_rails:install                   # Install LangGraphRB Rails integration"
    puts "  rake langgraphrb_rails:create_graph[name]        # Create a new LangGraphRB graph"
    puts "  rake langgraphrb_rails:create_controller[name]   # Create a new LangGraphRB controller"
    puts "  rake langgraphrb_rails:create_model[name]        # Create a new LangGraphRB model for state persistence"
    puts "  rake langgraphrb_rails:cleanup                   # Clean up expired LangGraphRB states"
    puts "  rake langgraphrb_rails:help                      # Show this help message"
  end
end
