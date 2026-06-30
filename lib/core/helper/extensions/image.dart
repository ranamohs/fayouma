extension GoogleDriveLinkConversion on String {
  String toImageLink() {
    // Check if the link is a Google Drive file link
    if (contains("drive.google.com/file/d/")) {
      // Extract the file ID from the link
      final fileId = split("/d/")[1].split("/")[0];
      // Return the direct image link
      return "https://drive.google.com/uc?export=views&id=$fileId";
    }
    // Return the original string if it's not a valid Google Drive link
    return this;
  }
}
