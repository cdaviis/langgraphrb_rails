namespace :langgraph_<%= file_name %> do
  desc "Process pending <%= class_name %> graph runs"
  task process: :environment do
    # Find queued runs for this graph
    runs = LanggraphRun.where(graph: "<%= class_name %>Graph", status: :queued)
    
    puts "Processing #{runs.count} pending <%= class_name %> graph runs..."
    
    runs.each do |run|
      puts "Queueing run ##{run.id}..."
      Langgraph::RunJob.perform_later(run.id)
    end
    
    puts "Done."
  end
  
  desc "Clean up expired <%= class_name %> graph runs"
  task cleanup: :environment do
    # Find expired runs
    expired = LanggraphRun.where(graph: "<%= class_name %>Graph")
                          .where("expires_at < ?", Time.current)
    
    count = expired.count
    puts "Cleaning up #{count} expired <%= class_name %> graph runs..."
    
    expired.destroy_all
    
    puts "Removed #{count} expired runs."
  end
end
