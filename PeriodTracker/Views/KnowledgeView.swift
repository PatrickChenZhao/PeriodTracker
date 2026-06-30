import SwiftUI

struct KnowledgeView: View {
    private var groupedArticles: [(String, [KnowledgeArticle])] {
        Dictionary(grouping: KnowledgeBase.articles, by: \.category)
            .sorted { $0.key < $1.key }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text(KnowledgeBase.disclaimer)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                ForEach(groupedArticles, id: \.0) { category, articles in
                    Section(category) {
                        ForEach(articles) { article in
                            NavigationLink(value: article) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(article.title)
                                        .font(.headline)
                                    Text(article.summary)
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("本地科普")
            .navigationDestination(for: KnowledgeArticle.self) { article in
                KnowledgeArticleDetailView(article: article)
            }
        }
    }
}

struct KnowledgeArticleDetailView: View {
    let article: KnowledgeArticle

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(article.category)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Text(article.title)
                    .font(.largeTitle.bold())

                Text(.init(article.markdown))
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text(KnowledgeBase.disclaimer)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding(.top, 12)
            }
            .padding()
        }
        .navigationTitle(article.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    KnowledgeView()
}
