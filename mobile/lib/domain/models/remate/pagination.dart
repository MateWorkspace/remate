final class PageRequest {
  const PageRequest({this.page = 1, this.pageSize = 25})
    : assert(page > 0),
      assert(pageSize > 0);

  final int page;
  final int pageSize;

  int get offset => (page - 1) * pageSize;
}

final class Page<T> {
  const Page({required this.items, required this.total, required this.request})
    : assert(total >= 0);

  final List<T> items;
  final int total;
  final PageRequest request;

  bool get hasNext => request.page * request.pageSize < total;
}
