@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZIVALUEHELPEQPCRITICALLY'
@ObjectModel.resultSet.sizeCategory: #XS
@Metadata.ignorePropagatedAnnotations: true
/*+[hideWarning] { "IDS" : [ "KEY_CHECK" ]  } */
define view entity ZIVALUEHELPEQPCRITICALLY as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T( p_domain_name: 'ZEQPCRITIC_DOM' )
{
    //key domain_name,
  key value_position,
  @Semantics.language: true
  //key language,
  value_low as Value,
  @Semantics.text: true
  text      as Description
}
