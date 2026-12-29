//
//  EnvironmentStatus.swift
//  WatchWhale
//
//  Created by Poojitha Irosha on 2026-12-29.
//

import DockerKit
import SwiftUI

struct EnvironmentStatus {
    let text: String
    let symbol: String
    let color: Color

    init(_ state: ContainerListModel.LoadState) {
        switch state {
        case .loading:
            text = "Checking…"
            symbol = "ellipsis.circle"
            color = .secondary
        case .loaded(let containers):
            let problems = containers.filter(\.needsAttention).count
            if problems > 0 {
                text =  problems == 1 ? "1 needs attention" : "\(problems) need attention"
                symbol = "exclamationmark.triangle.fill"
                color = .red
            } else {
                text = ContainerSummary(containers: containers).text
                symbol = "checkmark.circle.fill"
                color = .green
            }
            
        case .failed:
            text = "Can't connect"
            symbol = "wifi.slash"
            color = .gray
        }
    
    }
}
