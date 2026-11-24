@EndUserText.label: 'Maintenance Type VH'
@ObjectModel.resultSet.sizeCategory: #XS
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.ignorePropagatedAnnotations: true
/*+[hideWarning] { "IDS" : [ "KEY_CHECK" ]  } */
define view entity ZIVALUEHELPMAINTTYPE 
as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T( p_domain_name: 'ZMAINTTYPE_DOM' )
{
   //key domain_name,
  key value_position,
  @Semantics.language: true
  //key language,
  value_low as Value,
  @Semantics.text: true
  text      as Description
}
where language = $session.system_language
