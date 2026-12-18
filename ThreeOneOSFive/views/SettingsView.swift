import SwiftUI

struct SettingsView: View {
    let licenseScreen: Bool
    @Environment(\.dismiss) private var dismiss

    @AppStorage(AppLanguage.storageKey) private var savedLanguageCode = AppLanguage.english.rawValue
    @AppStorage(AppTheme.streamerModeStorageKey) private var savedStreamerMode = false

    @State private var draftLanguageCode = AppLanguage.english.rawValue
    @State private var draftStreamerMode = false
    @State private var showSaved = false

    init(licenseScreen: Bool = false) {
        self.licenseScreen = licenseScreen
    }

    private var language: AppLanguage {
        AppLanguage(rawValue: draftLanguageCode) ?? .english
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.pageBackground.ignoresSafeArea()
                VitaBannerVideo(isPlaying: true, resourceName: "background")
                    .ignoresSafeArea()
                    .scaleEffect(1.04)
                Color.black.opacity(0.16).ignoresSafeArea()
                FallingStarsBackground()

                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        header
                        languageSection
                        if !licenseScreen {
                            streamerSection
                            deviceSection
                        }
                        saveButton
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .padding(.bottom, 30)
                    .frame(maxWidth: 620)
                    .frame(maxWidth: .infinity)
                }
                .scrollIndicators(.hidden)
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .onAppear {
            draftLanguageCode = AppLanguage(rawValue: savedLanguageCode)?.rawValue ?? AppLanguage.english.rawValue
            draftStreamerMode = savedStreamerMode
        }
    }

    private var header: some View {
        VStack(spacing: 14) {
            AppLogoVideo(size: 86)
            HStack(spacing: 12) {
                Button { dismiss() } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(AppTheme.primaryText)
                    .frame(width: 38, height: 38)
                    .background(Color.white.opacity(0.07), in: Circle())
            }
            .buttonStyle(.plain)

                VStack(alignment: .leading, spacing: 3) {
                    Text("Robo iOS")
                        .font(.system(size: 30, weight: .heavy))
                    .foregroundStyle(AppTheme.primaryText)
                Text(language.text("settings.subtitle"))
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(AppTheme.secondaryText)
            }

                Spacer()
            }
        }
    }

    private var languageSection: some View {
        settingsCard(title: language.text("settings.language"), icon: "globe") {
            VStack(spacing: 0) {
                ForEach(AppLanguage.allCases) { option in
                    Button {
                        draftLanguageCode = option.rawValue
                    } label: {
                        HStack {
                            Text(option.displayName)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(AppTheme.primaryText)
                            Spacer()
                            if draftLanguageCode == option.rawValue {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(AppTheme.accent)
                            }
                        }
                        .padding(.vertical, 11)
                    }
                    .buttonStyle(.plain)
                    if option.id != AppLanguage.allCases.last?.id {
                        Rectangle().fill(AppTheme.hairline).frame(height: 0.5)
                    }
                }
            }
        }
    }

    private var streamerSection: some View {
        settingsCard(title: language.text("settings.streamer_mode"), icon: "record.circle") {
            HStack(spacing: 10) {
                Image(systemName: draftStreamerMode ? "record.circle.fill" : "record.circle")
                    .foregroundStyle(AppTheme.accent)
                VStack(alignment: .leading, spacing: 3) {
                    Text(language.text("settings.streamer_mode"))
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(AppTheme.primaryText)
                    Text(draftStreamerMode ? language.text("settings.streamer_on") : language.text("settings.streamer_off"))
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(AppTheme.secondaryText)
                }
                Spacer()
                Toggle("", isOn: $draftStreamerMode)
                    .labelsHidden()
                    .tint(AppTheme.accent)
            }
        }
    }

    private var deviceSection: some View {
        settingsCard(title: language.text("common.device"), icon: "iphone") {
            settingRow(language.text("dashboard.hardware_model"), AppInfo.displayMachineName)
            settingRow(language.text("settings.ios_version"), "\(AppInfo.osVersion) (\(AppInfo.osBuild))")
            settingRow(
                language.text("settings.current_version"),
                ExploitSupportPolicy.isSupported(
                    major: ProcessInfo.processInfo.operatingSystemVersion.majorVersion,
                    minor: ProcessInfo.processInfo.operatingSystemVersion.minorVersion,
                    patch: ProcessInfo.processInfo.operatingSystemVersion.patchVersion,
                    build: AppInfo.osBuild
                ) ? language.text("settings.supported") : language.text("settings.unsupported")
            )
        }
    }

    private var saveButton: some View {
        Button {
            savedLanguageCode = AppLanguage(rawValue: draftLanguageCode)?.rawValue ?? AppLanguage.english.rawValue
            savedStreamerMode = draftStreamerMode
            showSaved = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) { dismiss() }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: showSaved ? "checkmark.circle.fill" : "checkmark")
                Text(showSaved ? language.text("settings.saved") : language.text("settings.save"))
            }
            .font(.system(size: 16, weight: .bold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(AppTheme.accent, in: Capsule())
        }
        .buttonStyle(.plain)
    }

    private func settingsCard<Content: View>(title: String, icon: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 9) {
                Image(systemName: icon).foregroundStyle(AppTheme.accent)
                Text(title)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(AppTheme.primaryText)
                Spacer()
            }
            content()
        }
        .padding(16)
        .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay { RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(AppTheme.hairline, lineWidth: 0.5) }
    }

    private func settingRow(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(AppTheme.secondaryText)
            Spacer()
            Text(value)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(AppTheme.primaryText)
                .multilineTextAlignment(.trailing)
        }
    }
}
