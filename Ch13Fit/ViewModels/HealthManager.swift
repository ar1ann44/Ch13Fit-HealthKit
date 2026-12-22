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
    //let distance = HKQuantityType(.distanceWalkingRunning)
    
    // variable exposed to the UI
    var stepsToday = 0
    
    // daily step goal
    let dailyGoal = 10000
    
    // step 1 Ask for permission
    
    func requestPermissions() async throws {
        
        guard HKHealthStore.isHealthDataAvailable() else { return }
        
        // toShare means to write data into HealthApp
        // read == reading data from HealthApp
        
        try await store.requestAuthorization(toShare: [], read: [stepType])
        
        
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
}
