//
//  BridgefyLiveActivityLiveActivity.swift
//  BridgefyLiveActivity
//
//  Created by Gilberto Julian de la Orta Hernandez on 12/2/26.
//

import ActivityKit
import WidgetKit
import SwiftUI
import BridgefySDK

@available(iOS 26, *)
struct BridgefyLiveActivityLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: BLEActivityAttributes.self) { context in
            // MARK: - Lock Screen & Banner View
            LockScreenBannerView(connectedDevices: context.state.connectedDevices)
                .activityBackgroundTint(Color.black.opacity(0.85))
                .activitySystemActionForegroundColor(.white)
            
        } dynamicIsland: { context in
            let isConnected = context.state.connectedDevices > 0
            let statusColor: Color = isConnected ? .cyan : .orange
            
            return DynamicIsland {
                // MARK: - Expanded Dynamic Island
                DynamicIslandExpandedRegion(.leading) {
                    HStack(spacing: 8) {
                        ZStack {
                            Circle()
                                .fill(statusColor.opacity(0.2))
                                .frame(width: 32, height: 32)
                            Image(systemName: "antenna.radiowaves.left.and.right")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(statusColor)
                        }
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Bridgefy")
                                .font(.subheadline.bold())
                                .foregroundStyle(.white)
                            Text(isConnected ? "Mesh Active" : "Scanning...")
                                .font(.caption2)
                                .foregroundStyle(statusColor)
                        }
                    }
                    .padding(.leading, 4)
                }
                
                DynamicIslandExpandedRegion(.trailing) {
                    VStack(alignment: .trailing, spacing: 0) {
                        Text("\(context.state.connectedDevices)")
                            .font(.system(.title, design: .rounded).bold())
                            .foregroundStyle(.white)
                            .contentTransition(.numericText())
                        Text(context.state.connectedDevices == 1 ? "node" : "nodes")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.trailing, 4)
                }
                
                DynamicIslandExpandedRegion(.bottom) {
                    HStack {
                        Label(
                            isConnected
                                ? "Offline mesh ready for messaging"
                                : "Searching for nearby BLE peers",
                            systemImage: isConnected ? "checkmark.shield.fill" : "dot.radiowaves.left.and.right"
                        )
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.85))
                        
                        Spacer()
                        
                        // Live signal strength indicator
                        HStack(spacing: 3) {
                            ForEach(0..<3) { index in
                                RoundedRectangle(cornerRadius: 1.5)
                                    .fill(index < (isConnected ? 3 : 1) ? statusColor : Color.gray.opacity(0.4))
                                    .frame(width: 3, height: CGFloat(6 + (index * 3)))
                            }
                        }
                    }
                    .padding(.horizontal, 8)
                    .padding(.top, 4)
                }
                
            } compactLeading: {
                // MARK: - Compact Leading
                Image(systemName: "antenna.radiowaves.left.and.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(statusColor)
                    .padding(.leading, 2)
                
            } compactTrailing: {
                // MARK: - Compact Trailing
                HStack(spacing: 3) {
                    Text("\(context.state.connectedDevices)")
                        .font(.system(.subheadline, design: .rounded).bold())
                        .foregroundStyle(.white)
                        .contentTransition(.numericText())
                }
                .padding(.trailing, 2)
                
            } minimal: {
                // MARK: - Minimal View
                Image(systemName: "antenna.radiowaves.left.and.right")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(statusColor)
            }
            .keylineTint(statusColor)
        }
    }
}

// MARK: - Dedicated Lock Screen Subview
private struct LockScreenBannerView: View {
    let connectedDevices: Int
    
    private var isConnected: Bool { connectedDevices > 0 }
    private var accentColor: Color { isConnected ? .cyan : .orange }
    
    var body: some View {
        HStack(spacing: 12) {
            // Status icon with halo ring
            ZStack {
                Circle()
                    .fill(accentColor.opacity(0.18))
                    .frame(width: 44, height: 44)
                Circle()
                    .strokeBorder(accentColor.opacity(0.4), lineWidth: 1)
                    .frame(width: 44, height: 44)
                Image(systemName: "antenna.radiowaves.left.and.right")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(accentColor)
            }
            
            // Status details with layout priority so text gets maximum room
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text("Bridgefy Mesh")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                    
                    Text(isConnected ? "ONLINE" : "SCANNING")
                        .font(.system(size: 9, weight: .heavy))
                        .tracking(0.4)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(accentColor.opacity(0.25))
                        .foregroundStyle(accentColor)
                        .clipShape(Capsule())
                        .fixedSize()
                }
                
                Text(
                    isConnected
                    ? "Decentralized network ready to send messages"
                    : "Keep Bluetooth enabled to discover nearby nodes"
                )
                .font(.caption)
                .foregroundStyle(.white.opacity(0.75))
                .lineLimit(2)
                .minimumScaleFactor(0.9)
                .fixedSize(horizontal: false, vertical: true)
            }
            .layoutPriority(1)
            
            Spacer(minLength: 4)
            
            // Highlighted node counter
            VStack(alignment: .trailing, spacing: 0) {
                Text("\(connectedDevices)")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .contentTransition(.numericText())
                
                Text(connectedDevices == 1 ? "node" : "nodes")
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(.white.opacity(0.6))
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .background(Color.white.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .fixedSize()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 14)
    }
}

// MARK: - Xcode Previews
@available(iOS 26, *)
  #Preview("Lock Screen - States", as: .content, using: BLEActivityAttributes()) {
    BridgefyLiveActivityLiveActivity()
  } contentStates: {
    BLEActivityAttributes.ContentState(connectedDevices: 0)
    BLEActivityAttributes.ContentState(connectedDevices: 1)
    BLEActivityAttributes.ContentState(connectedDevices: 12)
  }
@available(iOS 26, *)
  #Preview("Dynamic Island - Expanded", as: .dynamicIsland(.expanded), using: BLEActivityAttributes()) {
    BridgefyLiveActivityLiveActivity()
  } contentStates: {
    BLEActivityAttributes.ContentState(connectedDevices: 5)
  }
@available(iOS 26, *)
  #Preview("Dynamic Island - Compact", as: .dynamicIsland(.compact), using: BLEActivityAttributes()) {
    BridgefyLiveActivityLiveActivity()
  } contentStates: {
    BLEActivityAttributes.ContentState(connectedDevices: 5)
  }
@available(iOS 26, *)
  #Preview("Dynamic Island - Minimal", as: .dynamicIsland(.minimal), using: BLEActivityAttributes()) {
    BridgefyLiveActivityLiveActivity()
  } contentStates: {
    BLEActivityAttributes.ContentState(connectedDevices: 5)
  }
