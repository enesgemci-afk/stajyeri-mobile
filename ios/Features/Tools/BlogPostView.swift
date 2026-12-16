//
//  BlogPostView.swift
//  Stajyeri
//
//  Kariyer Blogu yazı detayı — blok tipleri ve ilgili yazılar.
//  Web kaynağı: app/blog/[slug]/page.tsx.
//

import SwiftUI

struct BlogPostView: View {

    let post: BlogPostItem

    private var relatedPosts: [BlogPostItem] {
        BlogContent.relatedPosts(to: post)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.xxl) {
                headerSection
                articleSection
                nextStepSection
                relatedSection
            }
            .padding(.top, AppSpacing.lg)
            .padding(.bottom, AppSpacing.xxxl)
        }
        .background(AppColor.bg.ignoresSafeArea())
        .navigationTitle("Kariyer Blogu")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Başlık

    private var headerSection: some View {
        VStack(spacing: AppSpacing.sm) {
            Text(post.emoji)
                .font(.system(size: 42))

            Text(post.category)
                .fontTag()
                .foregroundColor(AppColor.primary)
                .padding(.horizontal, AppSpacing.sm)
                .padding(.vertical, AppSpacing.xs)
                .background(AppColor.primarySoft)
                .clipShape(Capsule())

            Text(post.title)
                .fontScreenTitle()
                .foregroundColor(AppColor.navy)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            Text("\(BlogContent.formatDate(post.date)) · \(post.readMin) dk okuma")
                .fontMeta()
                .foregroundColor(AppColor.textFaint)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, AppSpacing.md)
    }

    // MARK: - İçerik

    private var articleSection: some View {
        CardView(padding: AppSpacing.xl) {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                ForEach(post.blocks) { block in
                    blockView(block)
                }
            }
        }
        .padding(.horizontal, AppSpacing.md)
    }

    @ViewBuilder
    private func blockView(_ block: BlogContentBlock) -> some View {
        switch block.type {
        case .heading:
            Text(block.text)
                .font(.system(size: 19, weight: .bold))
                .foregroundColor(AppColor.textStrong)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, AppSpacing.xxs)

        case .listItem:
            HStack(alignment: .top, spacing: AppSpacing.xs) {
                Image(systemName: "checkmark")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(AppColor.primary)
                    .frame(width: 18, height: 20)
                    .accessibilityHidden(true)
                Text(block.text)
                    .fontBody()
                    .foregroundColor(AppColor.textMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }

        case .note:
            HStack(alignment: .top, spacing: AppSpacing.xs) {
                Image(systemName: "sparkles")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(AppColor.accent)
                    .frame(width: 18, height: 20)
                    .accessibilityHidden(true)
                Text(block.text)
                    .fontBody()
                    .foregroundColor(AppColor.textMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(AppSpacing.md)
            .background(AppColor.accentSoft)
            .overlay(
                RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                    .stroke(AppColor.accent.opacity(0.20), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous))

        case .paragraph:
            Text(block.text)
                .fontBody()
                .foregroundColor(AppColor.textMuted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: - Sonraki adım

    private var nextStepSection: some View {
        VStack(spacing: AppSpacing.md) {
            Text("Sıradaki adımını at")
                .fontCardTitle()
                .foregroundColor(.white)

            Text("Bu yazıdaki bilgileri kendi durumuna uyarlamak için araçlarımızı kullan.")
                .fontMeta()
                .foregroundColor(.white.opacity(0.58))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            NavigationLink {
                PatikaView()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "point.topleft.down.curvedto.point.bottomright.up")
                    Text("Staj Patikamı Oluştur")
                }
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(AppColor.onBrand)
                .padding(.horizontal, AppSpacing.md)
                .frame(minHeight: 44)
                .background(AppColor.primary)
                .clipShape(Capsule())
            }
            .buttonStyle(.plain)

            Link(destination: URL(string: "https://www.stajyeri.net/meslek")!) {
                HStack(spacing: 6) {
                    Image(systemName: "book.fill")
                    Text("Alan Rehberleri")
                }
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(.white)
                .padding(.horizontal, AppSpacing.md)
                .frame(minHeight: 44)
                .background(.white.opacity(0.10))
                .overlay(
                    Capsule().stroke(.white.opacity(0.20), lineWidth: 1)
                )
                .clipShape(Capsule())
            }
            .buttonStyle(.plain)

            NavigationLink {
                JobSearchResultView()
            } label: {
                Text("İlanlara Göz At")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, AppSpacing.md)
                    .frame(minHeight: 44)
                    .background(.white.opacity(0.10))
                    .overlay(
                        Capsule().stroke(.white.opacity(0.20), lineWidth: 1)
                    )
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(AppSpacing.xl)
        .frame(maxWidth: .infinity)
        .background(
            LinearGradient(
                colors: [Color(hex: 0x0A1931), Color(hex: 0x10294D)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.xl, style: .continuous))
        .padding(.horizontal, AppSpacing.md)
    }

    // MARK: - İlgili yazılar

    private var relatedSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            Text("İlgili yazılar")
                .fontSectionTitle()
                .foregroundColor(AppColor.navy)
                .padding(.horizontal, AppSpacing.md)

            VStack(spacing: AppSpacing.sm) {
                ForEach(relatedPosts) { related in
                    NavigationLink {
                        BlogPostView(post: related)
                    } label: {
                        VStack(alignment: .leading, spacing: AppSpacing.xs) {
                            HStack(spacing: AppSpacing.xs) {
                                Text(related.emoji)
                                    .font(.system(size: 22))
                                Text(related.category)
                                    .fontTag()
                                    .foregroundColor(AppColor.primary)
                            }

                            Text(related.title)
                                .fontCardTitle()
                                .foregroundColor(AppColor.textStrong)
                                .fixedSize(horizontal: false, vertical: true)

                            HStack(spacing: 5) {
                                Text("Oku")
                                    .font(.system(size: 12, weight: .bold))
                                Image(systemName: "arrow.right")
                                    .font(.system(size: 10, weight: .bold))
                            }
                            .foregroundColor(AppColor.primary)
                        }
                        .padding(AppSpacing.lg)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(AppColor.surface)
                        .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous)
                                .stroke(AppColor.border, lineWidth: 1)
                        )
                        .cardShadow()
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, AppSpacing.md)
        }
    }
}

struct BlogPostView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            BlogPostView(post: BlogContent.posts[0])
        }
    }
}
