@EndUserText.label: 'File Upload'
define root abstract entity ZDERMM_A_FILE_UPLOAD
{
@UI.hidden: true
  DummyField        : abap_boolean;
  _StreamProperties : association [1] to ZDERMM_A_FILE_STREAM on 1 = 1;
}
