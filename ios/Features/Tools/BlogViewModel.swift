//
//  BlogViewModel.swift
//  Stajyeri
//
//  Kariyer Blogu kategori filtresi ve liste özeti.
//

import Foundation
import Combine

@MainActor
final class BlogViewModel: ObservableObject {

    @Published var selectedCategory: String?

    var posts: [BlogPostItem] {
        BlogContent.posts
    }

    var categories: [BlogCategoryItem] {
        BlogContent.categories
    }

    var filteredPosts: [BlogPostItem] {
        guard let selectedCategory else { return posts }
        return posts.filter { $0.category == selectedCategory }
    }

    /// Öne çıkan yazı — kategori filtresi varsa filtrelenmiş listenin ilki.
    /// (Android'deki davranışla birebir aynı.)
    var featuredPost: BlogPostItem {
        filteredPosts.first ?? posts[0]
    }

    var totalReadMinutes: Int {
        posts.reduce(0) { $0 + $1.readMin }
    }

    func postCount(for category: BlogCategoryItem) -> Int {
        posts.filter { $0.category == category.name }.count
    }

    func toggleCategory(_ category: String) {
        if selectedCategory == category {
            selectedCategory = nil
        } else {
            selectedCategory = category
        }
    }
}
