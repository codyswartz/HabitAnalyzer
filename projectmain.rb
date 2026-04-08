require 'json'

# Load session if one
def load_sessions
  if File.exist?("sessions.json")
    data = File.read("sessions.json")
    JSON.parse(data, symbolize_names: true)
  else
    []
  end
end

# Save session
def save_sessions(sessions)
  File.open("sessions.json", "w") do |file|
    file.write(JSON.pretty_generate(sessions))
  end
end

sessions = load_sessions

loop do
  puts "\n1. Add a Session"
  puts "2. Show Your Stats"
  puts "3. View Session History" #ADDED
  puts "4. Exit Program" #ADDED
  print "Choose an option: "

  choice = gets.chomp.to_i

  if choice == 1
    print "Hours studied this session: "
    hours = gets.chomp.to_f
    print "Amount of Breaks Taken: "
    breaks = gets.chomp.to_i

    #Date and Time of Session
    sessions << { hours: hours, breaks: breaks, date: Time.now }

    save_sessions(sessions)
    puts "Session saved"

  elsif choice == 2
    total = sessions.map { |s| s[:hours] }.sum
    avg = sessions.empty? ? 0 : total / sessions.length.to_f
    total_breaks = sessions.map { |s| s[:breaks] }.sum

    score = (avg * 10) - (total_breaks * 2)

    puts "\nYour Studying Statistics"
    puts "Total Hours: #{total}"
    puts "Average Session: #{avg.round(2)}"
    puts "Total Breaks: #{total_breaks}"
    puts "Your Productivity Score: #{score.round(2)}"

    if avg < 2
      puts "Try to remove all distractions when studying."
    elsif score < 10
      puts "Make sure to take small breaks when studying for prolong periods of time."
    else
      puts "You have great study habits!"
    end

  #History
  elsif choice == 3
    puts "\nSession History"
    if sessions.empty?
      puts "No sessions recorded."
    else
      sessions.each_with_index do |s, i|
        puts "Session #{i + 1}: #{s[:hours]} hrs, #{s[:breaks]} breaks, Date: #{s[:date]}"
      end
    end

  elsif choice == 4
    puts "Exiting"
    break

  else
    puts "Invalid, Try again."
  end
end