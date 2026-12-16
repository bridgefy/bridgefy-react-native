//
//  BridgefyLiveActivityBundle.swift
//  BridgefyLiveActivity
//
//  Created by Gilberto Julian de la Orta Hernandez on 12/2/26.
//

import WidgetKit
import SwiftUI

@main
struct BridgefyLiveActivityBundle: WidgetBundle {
    var body: some Widget {
      if #available(iOS 26, *) {
        BridgefyLiveActivityLiveActivity()
      }
    }
}
