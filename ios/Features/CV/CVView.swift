//
//  CVView.swift
//  Stajyeri
//
//  CV Oluştur — özgeçmiş gücü özeti (ProgressRing), ListGroup bölümleri
//  ve alt sabit "Kaydet" eylem çubuğu. API_CONTRACT.md §4.7.
//
//  Tasarım sözleşmesi (bkz. kariyernet-arastirma.html):
//    • Teal = eylem/seçili, yeşil = tamam, gri = eksik.
//    • Kutu/çizgi yerine ListGroup + boşluk.
//    • İsteğe bağlı içerik (fotoğraf) CollapsibleSection ile gizlenir.
//    • Ana eylem daima ekranın altında (başparmak mesafesinde).
//

import SwiftUI
import PhotosUI
import UIKit

struct CVView: View {

    @StateObject private var viewModel = CVViewModel()
    @State private var selectedPhoto: PhotosPickerItem?
    @FocusState private var focusedField: Field?

    private enum Field {
        case skill, experience
    }

    private let checkColumns = [
        GridItem(.adaptive(minimum: 130), spacing: AppSpacing.xs, alignment: .leading)
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.xxl) {
                powerSection
                personalSection
                educationSection
                aboutSection
                skillsSection
                experiencesSection
                photoSection
            }
            .padding(.top, AppSpacing.lg)
            .padding(.bottom, AppSpacing.bottomBar)
        }
        .background(AppColor.bg.ignoresSafeArea())
        .navigationTitle("CV Oluştur")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            bottomBar
        }
        .task {
            await viewModel.load()
        }
        .onChange(of: selectedPhoto) { item in
            guard let item else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self),
                   let jpeg = CVViewModel.downsampledJPEG(from: data) {
                    viewModel.localPhoto = UIImage(data: jpeg)
                    await viewModel.uploadPhoto(data: jpeg)
                }
            }
        }
        .alert("Bilgi", isPresented: Binding(
            get: { viewModel.message != nil },
            set: { if !$0 { viewModel.message = nil } }
        )) {
            Button("Tamam", role: .cancel) { viewModel.message = nil }
        } message: {
            Text(viewModel.message ?? "")
        }
    }

    // MARK: - Özgeçmiş gücü özeti

    private var powerSection: some View {
        ListGroup(header: "Özgeçmiş gücü",
                  footer: "Eksik alanları tamamladıkça oran yükselir.") {
            HStack(alignment: .top, spacing: AppSpacing.md) {
                ProgressRing(progress: completion, size: 72)
                    .accessibilityLabel("Özgeçmiş doluluk oranı yüzde \(Int(completion * 100))")

                VStack(alignment: .leading, spacing: AppSpacing.sm) {
                    Text("%\(Int(completion * 100)) dolu")
                        .fontCardTitle()
                        .foregroundColor(AppColor.textStrong)

                    if missingChecks.isEmpty {
                        HStack(spacing: AppSpacing.xs) {
                            Image(systemName: "checkmark.seal.fill")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(AppColor.success)
                                .accessibilityHidden(true)
                            Text("Tüm alanlar tamamlandı. Harika!")
                                .fontMeta()
                                .foregroundColor(AppColor.success)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }

                    LazyVGrid(columns: checkColumns, spacing: AppSpacing.xs) {
                        ForEach(fieldChecks) { check in
                            HStack(spacing: 5) {
                                Image(systemName: check.isComplete ? "checkmark.circle.fill" : "circle")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(check.isComplete ? AppColor.success : AppColor.textFaint)
                                    .accessibilityHidden(true)
                                Text(check.title)
                                    .fontMeta()
                                    .foregroundColor(check.isComplete ? AppColor.textMuted : AppColor.textSoft)
                                    .lineLimit(1)
                            }
                            .accessibilityElement(children: .combine)
                            .accessibilityLabel("\(check.title): \(check.isComplete ? "tamam" : "eksik")")
                        }
                    }
                }
            }
            .padding(AppSpacing.md)
        }
    }

    // MARK: - Kişisel bilgiler

    private var personalSection: some View {
        ListGroup(header: "Kişisel bilgiler") {
            VStack(alignment: .leading, spacing: AppSpacing.lg) {
                AppTextField(label: "Ad Soyad",
                             placeholder: "Adınız ve soyadınız",
                             text: $viewModel.draft.fullName,
                             autocapitalization: .words,
                             textContentType: .name)

                AppTextField(label: "Telefon",
                             placeholder: "05XX XXX XX XX",
                             text: $viewModel.draft.phone,
                             keyboardType: .phonePad,
                             textContentType: .telephoneNumber)

                AppTextField(label: "E-posta",
                             placeholder: "ornek@eposta.com",
                             text: $viewModel.draft.email,
                             keyboardType: .emailAddress,
                             autocapitalization: .never,
                             textContentType: .emailAddress)

                AppPickerField(label: "Şehir",
                               options: AppConstants.turkeyCities,
                               selection: $viewModel.draft.city,
                               placeholder: "Şehrinizi seçin")
            }
            .padding(AppSpacing.md)
        }
    }

    // MARK: - Eğitim

    private var educationSection: some View {
        ListGroup(header: "Eğitim") {
            VStack(alignment: .leading, spacing: AppSpacing.lg) {
                AppPickerField(label: "Eğitim Seviyesi",
                               options: AppConstants.educationLevels,
                               selection: $viewModel.draft.educationLevel,
                               placeholder: "Seviyenizi seçin")

                FieldPickerField(label: "Meslek Alanı",
                                 selection: $viewModel.draft.fieldName,
                                 placeholder: "Alanınızı seçin")

                AppTextField(label: "Okul Adı",
                             placeholder: "Okulunuzun adı",
                             text: $viewModel.draft.schoolName,
                             autocapitalization: .words)
            }
            .padding(AppSpacing.md)
        }
    }

    // MARK: - Hakkında

    private var aboutSection: some View {
        ListGroup(header: "Hakkında",
                  footer: "Kendinden, hedeflerinden ve stajdan beklentinden kısaca bahset.") {
            TextEditor(text: $viewModel.draft.about)
                .fontBody()
                .foregroundColor(AppColor.textStrong)
                .frame(minHeight: 110)
                .padding(AppSpacing.xs)
                .background(AppColor.bg)
                .cornerRadius(AppRadius.md)
                .overlay(
                    RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                        .stroke(AppColor.border, lineWidth: 1)
                )
                .padding(AppSpacing.md)
                .accessibilityLabel("Kendini tanıt")
        }
    }

    // MARK: - Yetenekler

    private var skillsSection: some View {
        ListGroup(header: "Yetenekler",
                  footer: viewModel.draft.skills.isEmpty
                    ? "Henüz beceri eklemedin."
                    : "\(viewModel.draft.skills.count) beceri kayıtlı.") {
            chipsBlock(items: viewModel.draft.skills,
                       emptyText: "Henüz beceri eklemedin.",
                       remove: { viewModel.removeSkill($0) })

            ListDivider()

            HStack(spacing: AppSpacing.sm) {
                TextField("Örn. AutoCAD, Excel, İletişim", text: $viewModel.newSkill)
                    .fontBody()
                    .foregroundColor(AppColor.textStrong)
                    .focused($focusedField, equals: .skill)
                    .submitLabel(.done)
                    .onSubmit { viewModel.addSkill() }
                    .padding(.horizontal, 14)
                    .frame(minHeight: 48)
                    .background(AppColor.bg)
                    .cornerRadius(AppRadius.md)
                    .overlay(
                        RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                            .stroke(AppColor.border, lineWidth: 1)
                    )
                    .accessibilityLabel("Yeni beceri")

                Button {
                    viewModel.addSkill()
                } label: {
                    ZStack {
                        RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                            .fill(AppColor.primarySoft)
                        Image(systemName: "plus")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(AppColor.primary)
                    }
                    .frame(width: 48, height: 48)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Beceri ekle")
            }
            .padding(AppSpacing.md)
        }
    }

    // MARK: - Deneyimler

    private var experiencesSection: some View {
        ListGroup(header: "Deneyimler",
                  footer: viewModel.draft.experiences.isEmpty
                    ? "Staj, proje veya gönüllü çalışmalarını yazabilirsin."
                    : "\(viewModel.draft.experiences.count) deneyim kayıtlı.") {
            chipsBlock(items: viewModel.draft.experiences,
                       emptyText: "Henüz deneyim eklemedin.",
                       remove: { viewModel.removeExperience($0) })

            ListDivider()

            HStack(spacing: AppSpacing.sm) {
                TextField("Örn. 2025 yazında atölye stajı", text: $viewModel.newExperience)
                    .fontBody()
                    .foregroundColor(AppColor.textStrong)
                    .focused($focusedField, equals: .experience)
                    .submitLabel(.done)
                    .onSubmit { viewModel.addExperience() }
                    .padding(.horizontal, 14)
                    .frame(minHeight: 48)
                    .background(AppColor.bg)
                    .cornerRadius(AppRadius.md)
                    .overlay(
                        RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                            .stroke(AppColor.border, lineWidth: 1)
                    )
                    .accessibilityLabel("Yeni deneyim")

                Button {
                    viewModel.addExperience()
                } label: {
                    ZStack {
                        RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                            .fill(AppColor.primarySoft)
                        Image(systemName: "plus")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(AppColor.primary)
                    }
                    .frame(width: 48, height: 48)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Deneyim ekle")
            }
            .padding(AppSpacing.md)
        }
    }

    /// Kaldırılabilir etiket bloğu (yetenek / deneyim ortak).
    private func chipsBlock(items: [String],
                            emptyText: String,
                            remove: @escaping (String) -> Void) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            if items.isEmpty {
                Text(emptyText)
                    .fontMeta()
                    .foregroundColor(AppColor.textFaint)
            } else {
                FlowChips(items: items, onRemove: remove)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(AppSpacing.md)
    }

    // MARK: - Profil fotoğrafı (isteğe bağlı — kademeli açılım)

    private var photoSection: some View {
        CollapsibleSection(title: "Profil fotoğrafı (isteğe bağlı)",
                           systemImage: "camera") {
            HStack(spacing: AppSpacing.lg) {
                photoThumbnail

                VStack(alignment: .leading, spacing: AppSpacing.sm) {
                    Text("İşletmelerin seni tanımasını kolaylaştırır.")
                        .fontMeta()
                        .foregroundColor(AppColor.textSoft)
                        .fixedSize(horizontal: false, vertical: true)

                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        HStack(spacing: 6) {
                            if viewModel.isUploadingPhoto {
                                ProgressView()
                                    .progressViewStyle(.circular)
                                    .tint(AppColor.primary)
                            } else {
                                Image(systemName: "camera")
                                    .font(.system(size: 13, weight: .semibold))
                                Text("Fotoğraf Seç")
                                    .fontMeta()
                            }
                        }
                        .frame(minHeight: 44)
                        .padding(.horizontal, AppSpacing.lg)
                        .background(AppColor.primarySoft)
                        .foregroundColor(AppColor.primary)
                        .cornerRadius(AppRadius.md)
                    }
                    .accessibilityLabel("Profil fotoğrafı seç")
                }

                Spacer(minLength: 0)
            }
            .padding(AppSpacing.md)
        }
    }

    @ViewBuilder
    private var photoThumbnail: some View {
        ZStack {
            Circle()
                .fill(AppColor.primarySoft)
                .frame(width: 84, height: 84)

            if let localPhoto = viewModel.localPhoto {
                Image(uiImage: localPhoto)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 84, height: 84)
                    .clipShape(Circle())
            } else if let urlString = viewModel.draft.photoUrl, let url = URL(string: urlString) {
                AsyncImage(url: url) { phase in
                    if case .success(let image) = phase {
                        image.resizable().scaledToFill()
                    } else {
                        Image(systemName: "person.fill")
                            .foregroundColor(AppColor.primary)
                    }
                }
                .frame(width: 84, height: 84)
                .clipShape(Circle())
            } else {
                Image(systemName: "person.fill")
                    .font(.system(size: 28, weight: .regular))
                    .foregroundColor(AppColor.primary)
            }
        }
        .accessibilityLabel("Profil fotoğrafı")
    }

    // MARK: - Alt sabit eylem çubuğu

    private var bottomBar: some View {
        BottomActionBar {
            BarPrimaryButton(title: "Kaydet", isLoading: viewModel.isSaving) {
                focusedField = nil
                Task { await viewModel.save() }
            }
        }
    }

    // MARK: - Doluluk oranı (10 alan)

    private var fieldChecks: [CVFieldCheck] {
        let draft = viewModel.draft
        return [
            CVFieldCheck(id: "full_name", title: "Ad soyad", isComplete: Self.filled(draft.fullName)),
            CVFieldCheck(id: "phone", title: "Telefon", isComplete: Self.filled(draft.phone)),
            CVFieldCheck(id: "email", title: "E-posta", isComplete: Self.filled(draft.email)),
            CVFieldCheck(id: "city", title: "Şehir", isComplete: Self.filled(draft.city)),
            CVFieldCheck(id: "education_level", title: "Eğitim seviyesi", isComplete: Self.filled(draft.educationLevel)),
            CVFieldCheck(id: "field_name", title: "Meslek alanı", isComplete: Self.filled(draft.fieldName)),
            CVFieldCheck(id: "school_name", title: "Okul adı", isComplete: Self.filled(draft.schoolName)),
            CVFieldCheck(id: "about", title: "Hakkında", isComplete: Self.filled(draft.about)),
            CVFieldCheck(id: "skills", title: "Yetenekler", isComplete: !draft.skills.isEmpty),
            CVFieldCheck(id: "experiences", title: "Deneyimler", isComplete: !draft.experiences.isEmpty)
        ]
    }

    private var missingChecks: [CVFieldCheck] {
        fieldChecks.filter { !$0.isComplete }
    }

    private var completion: Double {
        guard !fieldChecks.isEmpty else { return 0 }
        return Double(fieldChecks.filter { $0.isComplete }.count) / Double(fieldChecks.count)
    }

    private static func filled(_ value: String?) -> Bool {
        guard let value else { return false }
        return !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}

// MARK: - CV kontrol kalemi

private struct CVFieldCheck: Identifiable {
    let id: String
    let title: String
    let isComplete: Bool
}

// MARK: - Chip akışı (kaldırılabilir etiketler)

private struct FlowChips: View {
    let items: [String]
    let onRemove: (String) -> Void

    private let columns = [
        GridItem(.adaptive(minimum: 110), spacing: AppSpacing.sm, alignment: .leading)
    ]

    var body: some View {
        LazyVGrid(columns: columns, spacing: AppSpacing.sm) {
            ForEach(items, id: \.self) { item in
                HStack(spacing: 6) {
                    Text(item)
                        .fontMeta()
                        .foregroundColor(AppColor.primary)
                        .lineLimit(1)
                    Button {
                        onRemove(item)
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 9, weight: .black))
                            .foregroundColor(AppColor.primary)
                            .frame(minWidth: 24, minHeight: 24)
                    }
                    .accessibilityLabel("\(item) etiketini kaldır")
                }
                .padding(.horizontal, 10)
                .frame(minHeight: 36)
                .background(AppColor.primarySoft)
                .overlay(
                    Capsule().stroke(AppColor.primarySoft20, lineWidth: 1)
                )
                .clipShape(Capsule())
            }
        }
    }
}

struct CVView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            CVView()
        }
        .environmentObject(SessionManager.shared)
    }
}