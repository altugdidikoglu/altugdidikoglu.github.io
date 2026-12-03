# Render accessible static HTML; JavaScript only adds filtering.
render_publications <- function(path = "content/publications.json") {
  catalog <- jsonlite::fromJSON(path, simplifyVector = FALSE)
  records <- catalog$publications
  esc <- function(x) as.character(htmltools::htmlEscape(as.character(x), attribute = TRUE))
  out <- function(...) cat(..., "\n", sep = "")
  stopifnot(length(records) > 0)
  for (p in records) stopifnot(all(p$tags %in% catalog$topics), nzchar(p$title), nzchar(p$url))
  article_count <- sum(vapply(records, function(p) p$kind == 'article', logical(1)))
  proceeding_count <- sum(vapply(records, function(p) p$kind == 'proceeding', logical(1)))
  out('<div class="publication-library">')
  out('<div class="pub-intro"><p class="pub-kicker">RESEARCH &amp; PUBLICATIONS</p>',
      '<p class="pub-totals"><span><strong>', article_count, '</strong> ', if (article_count == 1) 'article' else 'articles', '</span><span aria-hidden="true">·</span><span><strong>', proceeding_count, '</strong> conference ', if (proceeding_count == 1) 'proceeding' else 'proceedings', '</span></p>',
      '<a class="scholar-link" href="https://scholar.google.com.tr/citations?user=q4pq0fIAAAAJ&amp;hl=tr">View Google Scholar <span aria-hidden="true">↗</span></a></div>')
  out('<div class="pub-tools" hidden><div class="pub-fields">',
      '<div class="pub-search"><label for="pub-search">Search publications</label><input id="pub-search" type="search" placeholder="Title, author, journal or DOI…" autocomplete="off"></div>',
      '<div><label for="pub-year">Year</label><select id="pub-year"><option value="">All years</option>')
  for (year in sort(unique(vapply(records, function(p) p$year, numeric(1))), decreasing = TRUE)) out('<option value="',year,'">',year,'</option>')
  out('</select></div><div><label for="pub-kind">Publication type</label><select id="pub-kind"><option value="">All types</option><option value="article">Journals</option><option value="proceeding">Proceedings</option></select></div></div>',
      '<fieldset class="pub-topics"><legend>Explore by topic</legend><div class="pub-topic-options"><button type="button" class="topic-filter" data-topic="" aria-pressed="true">All topics</button>')
  for (topic in catalog$topics) out('<button type="button" class="topic-filter" data-topic="',esc(topic),'" aria-pressed="false">',esc(topic),'</button>')
  out('</div></fieldset><div class="pub-filter-footer"><p id="pub-count" role="status" aria-live="polite"></p><button type="button" id="pub-reset">Reset filters</button></div></div>')
  out('<p id="pub-empty" hidden>No publications match these filters. Try another topic, year, or search term.</p>')
  render_card <- function(p) {
    tags_json <- esc(jsonlite::toJSON(unlist(p$tags), auto_unbox = FALSE))
    out('<article class="pub-card" data-year="',p$year,'" data-kind="',esc(p$kind),'" data-tags="',tags_json,'">',
        '<div class="pub-card-main"><p class="pub-journal">',esc(p$journal),' <span>· ',p$year,'</span></p>',
        '<h3 class="pub-title"><a href="',esc(p$url),'">',esc(p$title),'</a></h3>')
    authors <- gsub('\\*\\*(.*?)\\*\\*', '<strong>\\1</strong>', esc(p$authors))
    out('<p class="pub-authors">',authors,'</p>')
    out('<div class="pub-tags" aria-label="Research topics">')
    for (tag in p$tags) out('<span>',esc(tag),'</span>')
    out('</div><a class="pub-doi" href="',esc(p$url),'">',if(nzchar(p$doi)) paste0('DOI: ',esc(p$doi)) else 'View publication',' <span aria-hidden="true">↗</span></a></div>')
    if (nzchar(p$doi) || (!is.null(p$altmetric_handle) && nzchar(p$altmetric_handle))) {
      attr <- if(nzchar(p$doi)) paste0('data-doi="',esc(p$doi),'"') else paste0('data-handle="',esc(p$altmetric_handle),'"')
      out('<div class="pub-attention" aria-label="Altmetric attention"><span class="pub-attention-label">ALTMETRIC</span><div class="altmetric-embed" data-badge-type="medium-donut" ',attr,'></div></div>')
    }
    out('</article>')
  }
  for (kind in c('article','proceeding')) {
    subset <- Filter(function(p) p$kind == kind, records)
    years <- sort(unique(vapply(subset, function(p) p$year, numeric(1))), decreasing = TRUE)
    if (kind == 'proceeding') out('<section class="pub-proceedings"><h2>Conference proceedings</h2>')
    for (year in years) {
      items <- Filter(function(p) p$year == year, subset)
      out('<section class="pub-year-group" aria-labelledby="',kind,'-',year,'"><div class="pub-year-heading"><h2 id="',kind,'-',year,'">',year,'</h2><span class="pub-year-count">',length(items),if(length(items)==1) ' publication' else ' publications','</span></div>')
      for (p in items) render_card(p)
      out('</section>')
    }
    if (kind == 'proceeding') out('</section>')
  }
  out('</div>')
}
