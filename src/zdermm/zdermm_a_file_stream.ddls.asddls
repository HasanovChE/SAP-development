@EndUserText.label: 'Stream Property'
define root abstract entity ZDERMM_A_FILE_STREAM
{
  @Semantics.largeObject.mimeType: 'mimetype'
  @Semantics.largeObject.fileName: 'filename'
  @EndUserText.label: 'File'
  filecontent : abap.rawstring(0);

  @UI.hidden: true
  mimetype    : abap.char(133);
  @UI.hidden: true
  filename    : abap.char(133);
}
