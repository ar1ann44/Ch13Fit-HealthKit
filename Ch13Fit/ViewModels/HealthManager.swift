//
//  HealthManager.swift
//  Ch13Fit
//
//  Created by Ariana Osuna  on 16/12/26.
//

import HealthKit
import Foundation

@Observable
class HealthManager{
    
    // manager
    let store = HKHealthStore()
    
    // create the unit type that we want
    let stepType = HKQuantityType(.stepCount)
    let distance = HKQuantityType(.distanceWalkingRunning)
    
    // variable exposed to the UI
    var stepsToday = 0
    var distanceToday = 0.0 // in kilometers
    var weekSteps: [DaySteps] = []
    
    // daily step goal
    let dailyGoal = 10000
    
    // step 1 Ask for permission
    
    func requestPermissions() async throws {
        
        guard HKHealthStore.isHealthDataAvailable() else { return }
        
        // toShare means to write data into HealthApp
        // read == reading data from HealthApp
        
        try await store.requestAuthorization(toShare: [], read: [stepType, distance])
        
        
    }
    
    func fetchTodaySteps() async throws {
        // SECTION 1: CREATE A TIME WINDOW TO FETCH THE SAMPLES
        // Ex: From today means, 12 to current time
        
        let start = Calendar.current.startOfDay(for: .now)
        
        let today = HKQuery.predicateForSamples(withStart: start, end: .now)
        
        // SECTION 2: QUERY SECTION, BUID A QUERY USING THE TIME FRAME/WINDOW TO FETCH THE DATA
        let query = HKStatisticsQueryDescriptor(
            predicate: .quantitySample(type: stepType, predicate: today),
            options: .cumulativeSum
        )
        
        // SECTION 3 EXECUTE THE QUERY AND PARSE THE DATA!
        
        let result = try await query.result(for: store)
        let sum = result?.sumQuantity()
        stepsToday = Int(sum?.doubleValue(for: .count()) ?? 0)
        
        
    }
    
    // same steps as fetchTodaySteps, but with the distance
    func fetchTodayDistance() async throws {
        // SECTION 1: time window, from 12 am to now
        let start = Calendar.current.startOfDay(for: .now)
        let today = HKQuery.predicateForSamples(withStart: start, end: .now)
        
        // SECTION 2: query that adds all the distance of today
        let query = HKStatisticsQueryDescriptor(
            predicate: .quantitySample(type: distance, predicate: today),
            options: .cumulativeSum
        )
        
        // SECTION 3: execute the query and convert the result to kilometers
        let result = try await query.result(for: store)
        let sum = result?.sumQuantity()
        distanceToday = sum?.doubleValue(for: .meterUnit(with: .kilo)) ?? 0
    }
    
    // steps of the last 7 days, one total for each day
    func fetchWeekSteps() async throws {
        // SECTION 1: time window, from 6 days ago to now
        let today = Calendar.current.startOfDay(for: .now)
        let start = Calendar.current.date(byAdding: .day, value: -6, to: today)!
        let week = HKQuery.predicateForSamples(withStart: start, end: .now)
        
        // SECTION 2: query that makes one group for each day
        let query = HKStatisticsCollectionQueryDescriptor(
            predicate: .quantitySample(type: stepType, predicate: week),
            options: .cumulativeSum,
            anchorDate: today,
            intervalComponents: DateComponents(day: 1)
        )
        
        // SECTION 3: execute the query and save the steps of each day
        let result = try await query.result(for: store)
        var days: [DaySteps] = []
        
        for number in 0..<7 {
            let date = Calendar.current.date(byAdding: .day, value: number, to: start)!
            let sum = result.statistics(for: date)?.sumQuantity()
            let steps = Int(sum?.doubleValue(for: .count()) ?? 0)
            days.append(DaySteps(date: date, steps: steps))
        }
        
        weekSteps = days
    }
}
