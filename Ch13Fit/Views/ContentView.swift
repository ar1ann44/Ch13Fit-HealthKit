//
//  ContentView.swift
//  Ch13Fit
//
//  Created by Ariana Osuna  on 16/12/26.
//

import SwiftUI

struct ContentView: View {
    @State var health = HealthManager()
    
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
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Today")
            // pull down to update the steps
            .refreshable {
                try? await health.fetchTodaySteps()
            }
        }
        .task {
            try? await health.requestPermissions()
            try? await health.fetchTodaySteps()
        }
    }
    
    // card with the steps and the progress
    private var stepsCard: some View {
        VStack(alignment: .leading, spacing: 16){
            Label("Steps", systemImage: "figure.walk")
                .font(.headline)
                .foregroundStyle(.green)
            
            Text(health.stepsToday, format: .number)
                .font(.system(size: 60, weight: .bold))
            
            ProgressView(value: Double(progress), total: Double(health.dailyGoal))
                .tint(.green)
            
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
}

#Preview {
    ContentView()
}
