//
//  AssistantButton.swift
//  OutLoud
//
//  Created by Fort on 16/05/2025.
//

import Foundation
import SwiftUI

struct GlowingCircleView: View {
    @State private var rotate = false
    @State private var pulse = false

    var body: some View {
        ZStack {
            // Outer Glowing Ring
            Circle()
                .stroke(
                    AngularGradient(
                        gradient: Gradient(colors: [.mint, .cyan, .purple, .mint]),
                        center: .center
                    ),
                    lineWidth: 10
                )
                .frame(width: 250, height: 250)
                .scaleEffect(pulse ? 1.05 : 0.95)
                .blur(radius: 3)
                .shadow(color: Color.cyan.opacity(0.6), radius: 20, x: 0, y: 0)
                .rotationEffect(.degrees(rotate ? 360 : 0))
                .animation(.linear(duration: 6).repeatForever(autoreverses: false), value: rotate)
                .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: pulse)

            // Inner Subtle Glow Ring
            Circle()
                .stroke(
                    AngularGradient(
                        gradient: Gradient(colors: [.purple.opacity(0.5), .mint.opacity(0.5)]),
                        center: .center
                    ),
                    lineWidth: 6
                )
                .frame(width: 200, height: 200)
                .blur(radius: 2)
                .shadow(color: Color.white.opacity(0.2), radius: 5)


        }
        .frame(width: 300, height: 300)
        .onAppear {
            rotate = true
            pulse = true
        }
        .background(Color.black.ignoresSafeArea())
    }
}

struct MorphingGlowButton: View {
    // Animation states
    @State private var isAnimating = false
    @State private var pulseScale = 1.0
    @State private var rotationAngle = 0.0
    @State private var morphPhase = 0.0
    @State private var glowIntensity = 0.8
    
    // Colors
    let blacks: [Color] = [.blue, .purple, .cyan]
    let secondaryColors: [Color] = [.mint, .teal, .indigo]
    
    var body: some View {
        ZStack {
            // Background glow effect
            Circle()
                .fill(Color.black)
                .frame(width: 300, height: 300)
                .shadow(color: Color.blue.opacity(glowIntensity), radius: 30)
            
            // Outer ring - similar to image 2
            Circle()
                .stroke(
                    AngularGradient(
                        gradient: Gradient(colors: blacks),
                        center: .center
                    ),
                    lineWidth: 4
                )
                .frame(width: 220, height: 220)
                .blur(radius: 2)
                .rotationEffect(.degrees(isAnimating ? 360 : 0))
                .animation(.linear(duration: 12).repeatForever(autoreverses: false), value: isAnimating)
            


            
            // Center pulse
            Circle()
                .fill(
                    RadialGradient(
                        gradient: Gradient(colors: [.white, .cyan.opacity(0.8), .clear]),
                        center: .center,
                        startRadius: 5,
                        endRadius: 50
                    )
                )
                .frame(width: 60, height: 60)
                .scaleEffect(pulseScale)
                .animation(
                    Animation.easeInOut(duration: 2)
                        .repeatForever(autoreverses: true),
                    value: pulseScale
                )
        }
        .onAppear {
            // Start all animations
            isAnimating = true
            withAnimation(Animation.linear(duration: 8).repeatForever(autoreverses: false)) {
                rotationAngle = 360
            }
            withAnimation(Animation.easeInOut(duration: 4).repeatForever(autoreverses: true)) {
                pulseScale = 1.2
            }
            withAnimation(Animation.easeInOut(duration: 10).repeatForever(autoreverses: true)) {
                morphPhase = 1.0
            }
            withAnimation(Animation.easeInOut(duration: 3).repeatForever(autoreverses: true)) {
                glowIntensity = 0.4
            }
        }
    }
}

struct OutloudVoiceButton: View {
    @State private var rotate = false
    @State private var pulse = false
    @State private var glow = false
    
    var body: some View {
        ZStack {
            // ⚡ BACKGROUND CIRCLE + GLOW
            Circle()
                .fill(Color.black)
                .frame(width: 300, height: 300)
                .shadow(color: Color.cyan.opacity(glow ? 0.6 : 0.3), radius: glow ? 30 : 10)
                .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: glow)
            
            // 🔄 OUTER ROTATING GLOW RING
            Circle()
                .stroke(
                    AngularGradient(
                        gradient: Gradient(colors: [.mint, .cyan, .purple, .mint]),
                        center: .center
                    ),
                    lineWidth: 10
                )
                .frame(width: 250, height: 250)
                .rotationEffect(.degrees(rotate ? 360 : 0))
                .blur(radius: 2)
                .shadow(color: Color.cyan.opacity(0.5), radius: 20)
                .animation(.linear(duration: 10).repeatForever(autoreverses: false), value: rotate)

            // ✨ INNER PULSING RING
            Circle()
                .stroke(
                    AngularGradient(
                        gradient: Gradient(colors: [.purple.opacity(0.4), .mint.opacity(0.4)]),
                        center: .center
                    ),
                    lineWidth: 6
                )
                .frame(width: 200, height: 200)
                .scaleEffect(pulse ? 1.05 : 0.95)
                .blur(radius: 1.5)
                .shadow(color: Color.white.opacity(0.2), radius: 5)
                .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: pulse)

        }
        .frame(width: 300, height: 300)
        .onAppear {
            rotate = true
            pulse = true
            glow = true
        }
        .background(Color.black.ignoresSafeArea())
    }
}


struct OldGlowingCircleView: View {
    @State private var animate = false

    var body: some View {
        ZStack {
            Circle()
                .stroke(
                    AngularGradient(
                        gradient: Gradient(colors: [.mint, .cyan, .purple, .mint]),
                        center: .center
                    ),
                    lineWidth: 8
                )
                .frame(width: 250, height: 250)
                .blur(radius: 2)
                .shadow(color: Color.white.opacity(0.5), radius: 10)
                .rotationEffect(.degrees(animate ? 360 : 0))
                .animation(.linear(duration: 5).repeatForever(autoreverses: false), value: animate)
        }
        .onAppear {
            animate = true
        }
    }
}


struct ModernAIAssistantButtonView: View {
    @State private var animateGradient = false
    @State private var animatePulse = false
    @State private var animateInnerGlow = false
    @State private var animateOuterShimmer = false

    // Define a more vibrant and modern color set for the gradient
    let gradientColors: [Color] = [
        .cyan.opacity(0.8),
        .blue.opacity(0.9),
        Color(red: 0.5, green: 0, blue: 1).opacity(0.9), // Electric Purple
        .pink.opacity(0.8),
        .purple.opacity(0.7),
        .cyan.opacity(0.8) // Repeat to make the loop smooth
    ]

    var body: some View {
        ZStack {
            // Background for context (you'd use your app's black background)
            // Color.black.ignoresSafeArea() // Uncomment to preview on black

            // 1. Outer Shimmering Layer (Subtle and wide)
            Circle()
                .stroke(
                    LinearGradient(
                        gradient: Gradient(colors: [Color.white.opacity(0.3), Color.blue.opacity(0.1), Color.clear]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 80
                )
                .frame(width: 350, height: 350)
                .blur(radius: animateOuterShimmer ? 60 : 40)
                .opacity(animateOuterShimmer ? 0.8 : 0.5)
                .rotationEffect(.degrees(animateOuterShimmer ? 720 : 0))
                .animation(Animation.easeInOut(duration: 8).repeatForever(autoreverses: true), value: animateOuterShimmer)

            // 2. Main Rotating Gradient Glow (Your original concept, enhanced)
            Circle()
                .stroke(
                    AngularGradient(
                        gradient: Gradient(colors: gradientColors),
                        center: .center,
                        startAngle: .degrees(animateGradient ? 360 : 0),
                        endAngle: .degrees(animateGradient ? 720 : 360) // Makes the gradient colors sweep
                    ),
                    style: StrokeStyle(lineWidth: 15, lineCap: .round, dash: [5, 30]) // Dashed for a more dynamic feel
                )
                .frame(width: 250, height: 250)
                .blur(radius: 8) // Increased blur for a softer, wider glow
                .shadow(color: .cyan.opacity(0.7), radius: 20, x: 0, y: 0)
                .shadow(color: .purple.opacity(0.5), radius: 30, x: 0, y: 0)
                .rotationEffect(.degrees(animateGradient ? -60 : 0)) // Counter-rotation or different speed
                .animation(.linear(duration: 6).repeatForever(autoreverses: false), value: animateGradient)

            // 3. Secondary Inner Glow (More focused)
            Circle()
                .fill(
                    RadialGradient(
                        gradient: Gradient(colors: [Color.blue.opacity(0.3), Color.purple.opacity(0.1), Color.clear]),
                        center: .center,
                        startRadius: 20,
                        endRadius: 100
                    )
                )
                .frame(width: 200, height: 200)
                .blur(radius: 5)
                .scaleEffect(animateInnerGlow ? 1.1 : 0.9)
                .opacity(animateInnerGlow ? 0.9 : 0.6)
                .animation(Animation.easeInOut(duration: 2.5).repeatForever(autoreverses: true), value: animateInnerGlow)


            

            // 5. Sparkle/Flare effect (using multiple small circles)
            ForEach(0..<8) { i in
                Circle()
                    .fill(gradientColors.randomElement()?.opacity(0.7) ?? .white.opacity(0.7))
                    .frame(width: animateInnerGlow ? CGFloat.random(in: 5...15) : 5, height: animateInnerGlow ? CGFloat.random(in: 5...20) : 5)
                    .blur(radius: animateInnerGlow ? CGFloat.random(in: 1...3) : 1)
                    .offset(x: CGFloat.random(in: -140...140), y: CGFloat.random(in: -140...140))
                    .opacity(animateInnerGlow ? Double.random(in: 0.3...0.8) : 0)
                    .animation(Animation.spring(response: 0.5, dampingFraction: 0.6).delay(Double(i) * 0.1).repeatForever(autoreverses: true), value: animateInnerGlow)
            }

        }
        .frame(width: 400, height: 400) // Adjust container frame as needed
        .onAppear {
            animateGradient = true
            animatePulse = true
            animateInnerGlow = true
            animateOuterShimmer = true
        }
    }
}

struct EnhancedGlowButton: View {
    // Animation states
    @State private var rotate = false
    @State private var pulse = false
    @State private var centerPulse = false
    @State private var glowIntensity = 0.8
    
    var body: some View {
        ZStack {
            // Background subtle glow
            Circle()
                .fill(Color.black)
                .frame(width: 300, height: 300)
                .shadow(color: Color.blue.opacity(glowIntensity), radius: 30)
            
            // Outer Glowing Ring
            Circle()
                .stroke(
                    AngularGradient(
                        gradient: Gradient(colors: [.mint, .cyan, .purple, .mint]),
                        center: .center
                    ),
                    lineWidth: 10
                )
                .frame(width: 250, height: 250)
                .scaleEffect(pulse ? 1.05 : 0.95)
                .blur(radius: 3)
                .shadow(color: Color.cyan.opacity(0.6), radius: 20, x: 0, y: 0)
                .rotationEffect(.degrees(rotate ? 360 : 0))
            
            // Inner Subtle Glow Ring
            Circle()
                .stroke(
                    AngularGradient(
                        gradient: Gradient(colors: [.purple.opacity(0.7), .mint.opacity(0.7)]),
                        center: .center
                    ),
                    lineWidth: 6
                )
                .frame(width: 200, height: 200)
                .blur(radius: 2)
                .shadow(color: Color.white.opacity(0.2), radius: 5)
                .rotationEffect(.degrees(rotate ? -180 : 0))
            
            // Inner circle with shadow
            Circle()
                .fill(Color.black)
                .frame(width: 120, height: 120)
                .shadow(color: Color.purple.opacity(0.5), radius: 10)
            
            // Center pulse
            Circle()
                .fill(
                    RadialGradient(
                        gradient: Gradient(colors: [.white, .cyan.opacity(0.8), .clear]),
                        center: .center,
                        startRadius: 5,
                        endRadius: 35
                    )
                )
                .frame(width: 80, height: 80)
                .scaleEffect(centerPulse ? 1.2 : 1.0)
            

        }
        .onAppear {
            // Start animations
            withAnimation(Animation.linear(duration: 10).repeatForever(autoreverses: false)) {
                rotate = true
            }
            withAnimation(Animation.easeInOut(duration: 3).repeatForever(autoreverses: true)) {
                pulse = true
            }
            withAnimation(Animation.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                centerPulse = true
            }
            withAnimation(Animation.easeInOut(duration: 4).repeatForever(autoreverses: true)) {
                glowIntensity = 0.4
            }
        }
    }
}
