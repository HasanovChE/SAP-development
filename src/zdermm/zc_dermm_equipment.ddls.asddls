@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText.label: 'PROJECTION CDS'

define root view entity ZC_DERMM_EQUIPMENT
  provider contract transactional_query as projection on ZI_DERMM_EQUIPMENT
{
    key EquipmentUUID,
    EquipmentID,
    EquipmentType,
    Model,
    SerialNumber,
    UnitCode,
    Location,
    Status,
    Criticality,
    ReadinessPercentage,
    LastServiceDate,
    NextServiceDate,
    CreatedBy,
    CreatedAt,
    LastChangedBy,
    LastChangedAt,
    LocalLastChangedAt,
    /* Associations */
    _Maintenance : redirected to composition child ZC_DERMM_MAINTENANCE
}
