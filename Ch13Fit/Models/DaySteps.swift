//
//  DaySteps.swift
//  Ch13Fit
//
//  Created by Ariana Osuna  on 21/12/26.
//

import Foundation

// steps of one day, used in the week chart
struct DaySteps: Identifiable {
    let date: Date
    let steps: Int
    
    var id: Date { date }
}
