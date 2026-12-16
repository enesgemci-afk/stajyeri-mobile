//
//  BlogListView.swift
//  Stajyeri
//
//  Kariyer Blogu — kategori filtreleri, öne çıkan yazı ve 9 yazılık liste.
//  Web kaynağı: app/blog/page.tsx.
//

import SwiftUI

struct BlogListView: View {

    @StateObject private var viewModel = BlogViewModel()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.xxl) {
                heroSection
                categoriesSection
                featuredSection
                postsSection
            }
            .padding(.bottom, AppSpacing.xxxl)
        }
        .background(AppColor.bg.ignoresSafeArea())
        .navigationTitle("Kariyer Blogu")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Hero

    private var heroSection: some View {
        VStack(spacing: AppSpacing.sm) {
            HStack(spacing: 6) {
                Image(systemName: "book.fill")
                    .font(.system(size: 13, weight: .bold))
                Text("\(viewModel.posts.count) rehber yazı · \(viewModel.totalReadMinutes) dk okuma")
                    .font(.system(size: 13, weight: .bold))
            }
            .foregroundColor(AppColor.cyan)
            .padding(.horizontal, AppSpacing.sm)
            .padding(.vertical, AppSpacing.xs)
            .background(AppColor.primary.opacity(0.20))
            .clipShape(Capsule())

            Text("Kariyer Blogu")
                .fontScreenTitle()
                .foregroundColor(.white)

            Text("Ücret hakları, belgeler, sınavlar ve başvuru taktikleri — sade dille.")
                .fontBody()
                .foregroundColor(.white.opacity(0.72))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, AppSpacing.lg)
        .padding(.vertical, AppSpacing.xxl)
        .frame(maxWidth: .infinity)
        .background(
            LinearGradient(
                colors: [Color(hex: 0x0A1931), Color(hex: 0x10294D)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .overlay(alignment: .top) {
            LinearGradient(
                colors: [AppColor.primary, AppColor.cyan, AppColor.accent],
                startPoint: .leading,
                endPoint: .trailing
            )
            .frame(height: 4)
        }
    }

    // MARK: - Kategoriler

    private var categoriesSection: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 155), spacing: AppSpacing.sm)],
                  spacing: AppSpacing.sm) {
            ForEach(viewModel.categories) { category in
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        viewModel.toggleCategory(category.name)
                    }
                } label: {
                    VStack(alignment: .leading, spacing: AppSpacing.sm) {
                        HStack(alignment: .top, spacing: AppSpacing.sm) {
                            ZStack {
                                RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                                    .fill(AppColor.surface)
                                    .frame(width: 44, height: 44)
                                Image(systemName: category.icon)
                                    .font(.system(size: 19, weight: .semibold))
                                    .foregroundColor(AppColor.primary)
                            }
                            .accessibilityHidden(true)

                            Spacer(minLength: 0)

                            Text("\(viewModel.postCount(for: category)) yazı")
                                .fontTag()
                                .foregroundColor(AppColor.primary)
                                .padding(.horizontal, AppSpacing.xs)
                                .padding(.vertical, AppSpacing.xxs)
                                .background(AppColor.primarySoft)
                                .clipShape(Capsule())
                        }

                        Text(category.name)
                            .fontCardTitle()
                            .foregroundColor(AppColor.textStrong)
                            .fixedSize(horizontal: false, vertical: true)

                        Text(category.description)
                            .fontMeta()
                            .foregroundColor(AppColor.textSoft)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(AppSpacing.md)
                    .frame(maxWidth: .infinity, minHeight: 132, alignment: .topLeading)
                    .background(viewModel.selectedCategory == category.name ? AppColor.primarySoft : AppColor.surface)
                    .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous)
                            .stroke(viewModel.selectedCategory == category.name ? AppColor.primary : AppColor.border,
                                    lineWidth: 1)
                    )
                    .cardShadow()
                }
                .buttonStyle(.plain)
                .accessibilityLabel(category.name)
                .accessibilityValue("\(viewModel.postCount(for: category)) yazı")
                .accessibilityHint(category.description)
                .accessibilityAddTraits(viewModel.selectedCategory == category.name ? [.isSelected, .isButton] : .isButton)
            }
        }
        .padding(.horizontal, AppSpacing.md)
    }

    // MARK: - Öne çıkan yazı

    private var featuredSection: some View {
        NavigationLink {
            BlogPostView(post: viewModel.featuredPost)
        } label: {
            VStack(alignment: .leading, spacing: AppSpacing.lg) {
                VStack(alignment: .leading, spacing: AppSpacing.md) {
                    Text("⭐ ÖNE ÇIKAN · \(viewModel.featuredPost.category)")
                        .fontTag()
                        .foregroundColor(AppColor.cyan)
                        .padding(.horizontal, AppSpacing.sm)
                        .padding(.vertical, AppSpacing.xxs)
                        .background(AppColor.primary.opacity(0.20))
                        .clipShape(Capsule())

                    Text("\(viewModel.featuredPost.emoji) \(viewModel.featuredPost.title)")
                        .fontSectionTitle()
                        .foregroundColor(.white)
                        .fixedSize(horizontal: false, vertical: true)

                    Text(viewModel.featuredPost.description)
                        .fontBody()
                        .foregroundColor(.white.opacity(0.70))
                        .fixedSize(horizontal: false, vertical: true)

                    HStack(spacing: AppSpacing.xs) {
                        Text("Yazıyı Oku")
                            .fontAppButton()
                        Image(systemName: "arrow.right")
                            .font(.system(size: 12, weight: .bold))
                    }
                    .foregroundColor(AppColor.onBrand)
                    .padding(.horizontal, AppSpacing.lg)
                    .frame(minHeight: 48)
                    .background(AppColor.primary)
                    .clipShape(Capsule())
                }

                HStack(spacing: AppSpacing.sm) {
                    blogStat(value: "\(viewModel.posts.count)", label: "rehber yazı", color: AppColor.cyan)
                    blogStat(value: "\(viewModel.totalReadMinutes)", label: "dk toplam okuma", color: AppColor.accent)
                    blogStat(value: "\(viewModel.categories.count)", label: "kategori", color: AppColor.success)
                }
            }
            .padding(AppSpacing.xl)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                LinearGradient(
                    colors: [Color(hex: 0x0A1931), Color(hex: 0x10294D)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.xl, style: .continuous))
            .overlay(alignment: .top) {
                LinearGradient(
                    colors: [AppColor.primary, AppColor.cyan, AppColor.accent],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .frame(height: 4)
            }
        }
        .buttonStyle(.plain)
        .padding(.horizontal, AppSpacing.md)
    }

    private func blogStat(value: String, label: String, color: Color) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: 26, weight: .bold))
                .foregroundColor(color)
            Text(label)
                .fontTag()
                .foregroundColor(.white.opacity(0.50))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Yazılar

    private var postsSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            SectionHeader(title: viewModel.selectedCategory ?? "Kariyer Blogu")
                .padding(.horizontal, AppSpacing.md)

            ListGroup {
                ForEach(viewModel.filteredPosts) { post in
                    NavigationLink {
                        BlogPostView(post: post)
                    } label: {
                        BlogPostRow(post: post)
                    }
                    .buttonStyle(.plain)

                    if post.id != viewModel.filteredPosts.last?.id {
                        ListDivider()
                    }
                }
            }
        }
    }
}

// MARK: - Blog satırı

private struct BlogPostRow: View {
    let post: BlogPostItem

    var body: some View {
        HStack(alignment: .top, spacing: AppSpacing.sm) {
            Text(post.emoji)
                .font(.system(size: 24))
                .frame(width: 38, height: 38)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 3) {
                Text(post.title)
                    .font(.system(size: 15.5, weight: .semibold))
                    .foregroundColor(AppColor.textStrong)
                    .fixedSize(horizontal: false, vertical: true)

                Text(post.category)
                    .fontTag()
                    .foregroundColor(AppColor.primary)

                Text("\(BlogContent.formatDate(post.date)) · \(post.readMin) dk okuma")
                    .fontMeta()
                    .foregroundColor(AppColor.textSoft)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)

            Image(systemName: "chevron.right")
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(AppColor.textFaint)
                .padding(.top, AppSpacing.xs)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, AppSpacing.md)
        .padding(.vertical, AppSpacing.sm)
        .frame(minHeight: 68)
        .contentShape(Rectangle())
    }
}

struct BlogListView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            BlogListView()
        }
    }
}
