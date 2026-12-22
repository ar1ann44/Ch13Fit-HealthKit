//
//  ContentView.swift
//  Ch13Fit
//
//  Created by Ariana Osuna  on 16/12/26.
//

import SwiftUI
import Charts

struct ContentView: View {
    @State var health = HealthManager()
    
    // name for the greeting
    let userName = "Ariana"
    
    // pink color for the app
    let mainColor = Color(red: 0.95, green: 0.35, blue: 0.65)
    
    // the bar stops at the goal, even if there are more steps
    var progress:Int {
        min(health.stepsToday, health.dailyGoal)
    }
    
    // percentage of the goal, it can be more than 100
    var percent:Int {
        health.stepsToday * 100 / health.dailyGoal
    }
    
    var body: some View {
        NavigationStack{
            ScrollView{
                VStack(alignment: .leading, spacing: 20){
                    // today's date
                    Text(Date.now, format: .dateTime.weekday(.wide).month().day())
                        .foregroundStyle(.secondary)
                    
                    stepsCard
                    distanceCard
                    weekCard
                }
                .padding()
            }
            .background(mainColor.opacity(0.1))
            .navigationTitle("Hi, \(userName)!")
            // pull down to update the data
            .refreshable {
                try? await health.fetchTodaySteps()
                try? await health.fetchTodayDistance()
                try? await health.fetchWeekSteps()
            }
        }
        .task {
            try? await health.requestPermissions()
            try? await health.fetchTodaySteps()
            try? await health.fetchTodayDistance()
            try? await health.fetchWeekSteps()
        }
    }
    
    // card with the steps and the progress
    private var stepsCard: some View {
        VStack(alignment: .leading, spacing: 16){
            Label("Steps", systemImage: "figure.walk")
                .font(.headline)
                .foregroundStyle(mainColor)
            
            Text(health.stepsToday, format: .number)
                .font(.system(size: 60, weight: .bold))
            
            ProgressView(value: Double(progress), total: Double(health.dailyGoal))
                .tint(mainColor)
            
            HStack{
                Text("\(percent)%")
                    .bold()
                Spacer()
                Text("Goal: \(health.dailyGoal)")
                    .foregroundStyle(.secondary)
            }
            .font(.subheadline)
            
            if health.stepsToday >= health.dailyGoal {
                Text("Goal completed!")
            } else {
                Text("\(health.dailyGoal - health.stepsToday) steps to go")
            }
        }
        .padding(20)
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(20)
    }
    
    // card with the walking distance
    private var distanceCard: some View {
        VStack(alignment: .leading, spacing: 16){
            Label("Distance", systemImage: "map")
                .font(.headline)
                .foregroundStyle(.purple)
            
            // distance with two decimals
            Text("\(health.distanceToday, specifier: "%.2f") km")
                .font(.system(size: 40, weight: .bold))
            
            Text("Walking and running today")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(20)
    }
    
    // card with a bar for each of the last 7 days
    private var weekCard: some View {
        VStack(alignment: .leading, spacing: 16){
            Label("Last 7 days", systemImage: "chart.bar.fill")
                .font(.headline)
                .foregroundStyle(mainColor)
            
            Chart(health.weekSteps) { day in
                BarMark(
                    x: .value("Day", day.date, unit: .day),
                    y: .value("Steps", day.steps)
                )
                // pink and purple bars
                .foregroundStyle(
                    LinearGradient(colors: [mainColor, .purple], startPoint: .top, endPoint: .bottom)
                )
            }
            // show the name of each day
            .chartXAxis {
                AxisMarks(values: .stride(by: .day)) { _ in
                    AxisValueLabel(format: .dateTime.weekday(.abbreviated), centered: true)
                }
            }
            .frame(height: 180)
        }
        .padding(20)
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(20)
    }
}

#Preview {
    ContentView()
}
