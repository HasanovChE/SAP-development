@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZC_DERMM_MAINTENANCE'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZC_DERMM_MAINTENANCE as projection on ZI_DERMM_MAINTENANCE
{
    key MaintenanceUUID,
    EquipmentUUID,
    MaintenanceID,
    MaintenanceType,
    Description,
    Status,
    PlannedDate,
    StartedAt,
    CompletedAt,
    Technician,
    CreatedBy,
    CreatedAt,
    LastChangedBy,
    LastChangedAt,
    MaintLocalLastChangedAt,
    /* Associations */
    _Equipment : redirected to parent ZC_DERMM_EQUIPMENT
}
