@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'zzzzzzzzzzzzzz'
@Metadata.ignorePropagatedAnnotations: true
define view entity zzzzzzzzzzzzzzz as select from /dmo/a_travel_cd
{
    key travel_uuid as TravelUuid,
    travel_id as TravelId,
    begin_date as BeginDate,
    end_date as EndDate,
    currency_code as CurrencyCode,
    description as Description,
    local_created_by as LocalCreatedBy,
    local_created_at as LocalCreatedAt,
    local_last_changed_by as LocalLastChangedBy,
    local_last_changed_at as LocalLastChangedAt,
    last_changed_at as LastChangedAt
}
