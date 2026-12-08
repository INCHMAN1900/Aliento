//
//  SettingView.swift
//  Aliento
//
//  Created by INCHMAN1900 on 2024/11/22.
//

import KeyboardShortcuts
import LaunchAtLogin
import SwiftUI

extension NSAlert {
    static func alert(_ text: String) {
        let alert = NSAlert()
        alert.messageText = text
        alert.runModal()
    }
}

struct SettingView: View {
    private static let soundNames = [
        "Basso", "Blow", "Bottle", "Frog", "Funk", "Glass", "Hero",
        "Morse", "Ping", "Pop", "Purr", "Sosumi", "Submarine", "Tink",
    ]

    @AppStorage(Keys.launchAtLoginKey) var launchAtLogin = false
    @AppStorage(Keys.showMenubarIcon) var showMenubarIcon = false
    @AppStorage(Keys.welcomeHasShown) var welcomeHasShown = false
    @AppStorage(Keys.playSoundOnSuccess) var playSoundOnSuccess = false
    @AppStorage(Keys.playSoundName) var playSoundName = "Blow"

    @State private var showWelcome = false
    @State private var permissionGranted = false
    @State private var timer: Timer?
    @State private var title = "Aliento"
    @State private var showFaceTimePopover = false

    var body: some View {
        VStack(spacing: 0) {
            formBuilder()
            footer()
        }
        .navigationTitle(title)
        .frame(width: 320)
        .onAppear {
            checkPermission()
            #if DEBUG
            welcomeHasShown = false
            #endif
            if !welcomeHasShown {
                showWelcome = true
                welcomeHasShown = true
            }
            if let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String {
                title = "Aliento v\(version)"
            }
        }
        .onDisappear {
            timer?.invalidate()
        }
        .sheet(isPresented: $showWelcome) {
            WelcomeView(permissionGranted: $permissionGranted) {
                showWelcome = false
            }
        }
    }

    func checkPermission() {
        permissionGranted = AlientoAppDelegate.instance?.checkAccessibility() ?? false
        if !permissionGranted {
            timer = Timer.scheduledTimer(withTimeInterval: 2, repeats: false) { _ in
                self.checkPermission()
            }
        }
    }

    @ViewBuilder
    func formBuilder() -> some View {
        Form {
            Section(
                content: {
                    Toggle("Launch at Login", isOn: $launchAtLogin)
                        .onChangeCompatible(of: launchAtLogin) {
                            LaunchAtLogin.isEnabled = launchAtLogin
                        }
                    Toggle("Menu Bar Icon", isOn: $showMenubarIcon)
                    HStack {
                        Text("Shortcut")
                        Spacer()
                        KeyboardShortcuts.Recorder(for: .clearNotifications)
                    }
                },
                header: {
                    Text("General")
                        .foregroundStyle(.secondary)
                }
            )
            Section(
                content: {
                    Toggle("Play Sound on Success", isOn: $playSoundOnSuccess)
                    HStack {
                        Text("Sound")
                        Spacer()
                        Picker(
                            selection: $playSoundName,
                            content: {
                                ForEach(Self.soundNames, id: \.self) { name in
                                    Text(name)
                                        .tag(name)
                                        .help(name)
                                }
                            },
                            label: {}
                        )
                        Button(
                            action: {
                                if let sound = NSSound(named: NSSound.Name(playSoundName)) {
                                    sound.play()
                                }
                            },
                            label: {
                                Text("Play")
                                    .help("Play")
                            }
                        )
                    }
                },
                header: {
                    Text("Sound")
                        .foregroundStyle(.secondary)
                }
            )
            Section(
                content: {
                    HStack {
                        Text("Call")
                        Image(systemName: "info.circle.fill")
                            .onTapGesture {
                                showFaceTimePopover.toggle()
                            }
                            .popover(isPresented: $showFaceTimePopover) {
                                VStack {
                                    HStack {
                                        Text("Initiate the conversation from FaceTime notification:")
                                        Spacer()
                                    }
                                    Divider()
                                    Image("FaceTimeCall")
                                        .resizable()
                                        .scaledToFit()
                                    Divider()
                                    HStack {
                                        Text("This notification can be dismissed using the shortcut above.")
                                        Spacer()
                                    }
                                }
                                .padding(12)
                            }
                        Spacer()
                        KeyboardShortcuts.Recorder(for: .faceTimeCall)
                    }
                },
                header: {
                    Text("FaceTime")
                        .foregroundStyle(.secondary)
                }
            )
            Section(
                content: {
                    HStack {
                        Text("Accessibility")
                        Spacer()
                        Button(
                            action: {
                                if AlientoAppDelegate.instance?.checkAccessibility() == true {
                                    NSAlert.alert("Permission Granted")
                                } else {
                                    AlientoAppDelegate.instance?.openAccessibilitySettings()
                                }
                            },
                            label: {
                                Text(permissionGranted ? "Permission Granted" : "Check")
                            }
                        )
                        .disabled(permissionGranted)
                    }
                    HStack {
                        Text("Update")
                        Spacer()
                        CheckForUpdatesView(updater: updaterController.updater)
                    }
                },
                header: {
                    Text("Permissions & Update")
                        .foregroundStyle(.secondary)
                }
            )
        }
        .formStyle(.grouped)
        .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder
    func footer() -> some View {
        VStack {
            Button("👾 Report Bugs") {
                if let url = URL(string: Constants.issuesURL) {
                    NSWorkspace.shared.open(url)
                }
            }
            Button("🌟 Request Features") {
                if let url = URL(string: Constants.issuesURL) {
                    NSWorkspace.shared.open(url)
                }
            }
            .padding(.bottom, 4)
            HStack(spacing: 4) {
                Text("Created by")
                Text("INCHMAN1900")
                    .underline()
                    .foregroundStyle(Color(.linkColor))
                    .onTapGesture {
                        if let url = URL(string: Constants.repositoryURL) {
                            NSWorkspace.shared.open(url)
                        }
                    }
                Text("with ❤️.")
            }
            .foregroundStyle(.secondary)
            .font(.system(size: 12))
        }
        .padding(12)
    }
}

#Preview {
    SettingView()
}
