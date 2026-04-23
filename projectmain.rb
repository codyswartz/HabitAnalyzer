require 'tk'
require 'json'

def load_sessions
  if File.exist?("sessions.json")
    data = File.read("sessions.json")
    JSON.parse(data, symbolize_names: true)
  else
    []
  end
end

def save_sessions(sessions)
  File.open("sessions.json", "w") do |file|
    file.write(JSON.pretty_generate(sessions))
  end
end

sessions = load_sessions

root = TkRoot.new { title "Study Habit Analyzer" }
root.geometry("500x400")

output = TkText.new(root) do
  height 15
  width 60
  pack
end

def display(output, text)
  output.insert('end', "\n#{text}")
  output.see('end')
end

def clear_output(output)
  output.delete("1.0", "end")
end

hours_entry = TkEntry.new(root).pack
breaks_entry = TkEntry.new(root).pack

#Add Session
TkButton.new(root) do
  text "Add Session"
  command proc {
    hours = hours_entry.get.to_f
    breaks = breaks_entry.get.to_i

    sessions << { hours: hours, breaks: breaks, date: Time.now }

    save_sessions(sessions)

    display(output, "Session saved: #{hours} hrs, #{breaks} breaks")

    hours_entry.delete(0, 'end')
    breaks_entry.delete(0, 'end')
  }
  pack
end

#Stats
TkButton.new(root) do
  text "Show Stats"
  command proc {
    clear_output(output)

    total = sessions.map { |s| s[:hours] }.sum
    avg = sessions.empty? ? 0 : total / sessions.length.to_f
    total_breaks = sessions.map { |s| s[:breaks] }.sum

    score = (avg * 10) - (total_breaks * 2)

    display(output, "Your Studying Statistics")
    display(output, "Total Hours: #{total}")
    display(output, "Average Session: #{avg.round(2)}")
    display(output, "Total Breaks: #{total_breaks}")
    display(output, "Productivity Score: #{score.round(2)}")

    if avg < 2
      display(output, "Try to remove all distractions when studying.")
    elsif score < 10
      display(output, "Make sure to take small breaks when studying for prolonged periods.")
    else
      display(output, "You have great study habits!")
    end
  }
  pack
end

#History
TkButton.new(root) do
  text "View History"
  command proc {
    clear_output(output)

    if sessions.empty?
      display(output, "No sessions recorded.")
    else
      sessions.each_with_index do |s, i|
        display(output, "Session #{i + 1}: #{s[:hours]} hrs, #{s[:breaks]} breaks, Date: #{s[:date]}")
      end
    end
  }
  pack
end

#Exit
TkButton.new(root) do
  text "Exit"
  command proc {
    exit
  }
  pack
end

Tk.mainloop