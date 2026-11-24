@AbapCatalog.sqlViewName: 'ZIT_ASSETS_V'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'I_IT_ASSETS'
@Metadata.ignorePropagatedAnnotations: true
define view ZI_IT_ASSETS as select from zit_assets
{
//    key asset_id as AssetId,
//    asset_name as AssetName,
////    asset_status as Status
key asset_id as AssetId,
asset_name as AssetName,
asset_status as AssetStatus
}
