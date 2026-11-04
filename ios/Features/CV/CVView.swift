//
//  CVView.swift
//  Stajyeri
//
//  CV Oluştur: kişisel bilgiler, eğitim, beceriler, deneyimler ve
//  opsiyonel fotoğraf (cv-photos bucket'ı). API_CONTRACT.md §4.7.
//

import SwiftUI
import PhotosUI

struct CVView: View {

    @StateObject private var viewModel = CVViewModel()
    @State private var selectedPhoto: PhotosPickerItem?
    @FocusState private var focusedField: Field?

    private enum Field {
        case skill, experience
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.xxl) {
                photoSection
                personalSection
                educationSection
                aboutSection
                skillsSection
                experiencesSection
                saveSection
            }
            .padding(AppSpacing.screen)
            .padding(.bottom, AppSpacing.xxxl)
        }
        .background(AppColor.bg.ignoresSafeArea())
        .navigationTitle("CV Oluştur")
        .navigationBarTitleDisplayMode(.inline)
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
    }

    // MARK: - Fotoğraf

    private var photoSection: some View {
        CardView(padding: AppSpacing.xl) {
            HStack(spacing: AppSpacing.lg) {
                photoThumbnail

                VStack(alignment: .leading, spacing: AppSpacing.sm) {
                    Text("Profil Fotoğrafı")
                        .fontCardTitle()
                        .foregroundColor(AppColor.navy)

                    Text("İsteğe bağlı. İşletmelerin seni tanımasını kolaylaştırır.")
                        .fontMeta()
                        .foregroundColor(AppColor.textSoft)
                        .fixedSize(horizontal: false, vertical: true)

                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        HStack(spacing: 6) {
                            if viewModel.isUploadingPhoto {
                                ProgressView()
                                    .progressViewStyle(.circular)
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

    // MARK: - Kişisel bilgiler

    private var personalSection: some View {
        CardView(padding: AppSpacing.xl) {
            VStack(alignment: .leading, spacing: AppSpacing.lg) {
                sectionTitle("Kişisel Bilgiler")

                if let message = viewModel.message {
                    NoticeBanner(text: message,
                                 style: message.contains("kaydedildi") || message.contains("yüklendi") ? .success : .danger,
                                 icon: "info.circle")
                }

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
        }
    }

    // MARK: - Eğitim

    private var educationSection: some View {
        CardView(padding: AppSpacing.xl) {
            VStack(alignment: .leading, spacing: AppSpacing.lg) {
                sectionTitle("Eğitim")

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
        }
    }

    // MARK: - Hakkımda

    private var aboutSection: some View {
        CardView(padding: AppSpacing.xl) {
            VStack(alignment: .leading, spacing: AppSpacing.sm) {
                sectionTitle("Kendini Tanıt")

                TextEditor(text: $viewModel.draft.about)
                    .fontBody()
                    .foregroundColor(AppColor.textStrong)
                    .frame(minHeight: 110)
                    .padding(8)
                    .background(AppColor.bg)
                    .cornerRadius(AppRadius.md)
                    .overlay(
                        RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                            .stroke(AppColor.border, lineWidth: 1)
                    )
                    .accessibilityLabel("Kendini tanıt")

                Text("Kendinden, hedeflerinden ve stajdan beklentinden kısaca bahset.")
                    .fontMeta()
                    .foregroundColor(AppColor.textFaint)
            }
        }
    }

    // MARK: - Beceriler

    private var skillsSection: some View {
        CardView(padding: AppSpacing.xl) {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                sectionTitle("Beceriler")

                if viewModel.draft.skills.isEmpty {
                    Text("Henüz beceri eklemedin.")
                        .fontMeta()
                        .foregroundColor(AppColor.textFaint)
                } else {
                    FlowChips(items: viewModel.draft.skills) { skill in
                        viewModel.removeSkill(skill)
                    }
                }

                HStack(spacing: AppSpacing.sm) {
                    TextField("Örn. AutoCAD, Excel, İletişim", text: $viewModel.newSkill)
                        .fontBody()
                        .foregroundColor(AppColor.textStrong)
                        .padding(.horizontal, 14)
                        .frame(minHeight: 48)
                        .background(AppColor.bg)
                        .cornerRadius(AppRadius.md)
                        .overlay(
                            RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                                .stroke(AppColor.border, lineWidth: 1)
                        )
                        .focused($focusedField, equals: .skill)
                        .submitLabel(.done)
                        .onSubmit {
                            viewModel.addSkill()
                        }
                        .accessibilityLabel("Beceri ekle")

                    Button {
                        viewModel.addSkill()
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 26, weight: .semibold))
                            .foregroundColor(AppColor.primary)
                            .frame(minWidth: 44, minHeight: 44)
                    }
                    .accessibilityLabel("Beceri ekle")
                }
            }
        }
    }

    // MARK: - Deneyimler

    private var experiencesSection: some View {
        CardView(padding: AppSpacing.xl) {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                sectionTitle("Deneyimler")

                if viewModel.draft.experiences.isEmpty {
                    Text("Henüz deneyim eklemedin. Staj, proje veya gönüllü çalışmalarını yazabilirsin.")
                        .fontMeta()
                        .foregroundColor(AppColor.textFaint)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    FlowChips(items: viewModel.draft.experiences) { experience in
                        viewModel.removeExperience(experience)
                    }
                }

                HStack(spacing: AppSpacing.sm) {
                    TextField("Örn. 2025 yazında atölye stajı", text: $viewModel.newExperience)
                        .fontBody()
                        .foregroundColor(AppColor.textStrong)
                        .padding(.horizontal, 14)
                        .frame(minHeight: 48)
                        .background(AppColor.bg)
                        .cornerRadius(AppRadius.md)
                        .overlay(
                            RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                                .stroke(AppColor.border, lineWidth: 1)
                        )
                        .focused($focusedField, equals: .experience)
                        .submitLabel(.done)
                        .onSubmit {
                            viewModel.addExperience()
                        }
                        .accessibilityLabel("Deneyim ekle")

                    Button {
                        viewModel.addExperience()
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 26, weight: .semibold))
                            .foregroundColor(AppColor.primary)
                            .frame(minWidth: 44, minHeight: 44)
                    }
                    .accessibilityLabel("Deneyim ekle")
                }
            }
        }
    }

    private var saveSection: some View {
        PrimaryButton(title: "CV'yi Kaydet", isLoading: viewModel.isSaving) {
            focusedField = nil
            Task { await viewModel.save() }
        }
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title)
            .fontSectionTitle()
            .foregroundColor(AppColor.navy)
    }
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