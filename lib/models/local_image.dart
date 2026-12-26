class LocalImage {
  final String? path;

  /// Original entry name, independent of the on-disk extraction layout.
  final String? archiveEntryName;
  final String? url;
  final Map<String, String>? headers;

  const LocalImage({this.path, this.url, this.headers, this.archiveEntryName});

  bool get isLocal => path != null;
  bool get isRemote => url != null;
}
