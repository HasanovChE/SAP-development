@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'DERMM Maintenance'

define view entity ZI_DERMM_MAINTENANCE
  as select from zdermm_mnt

  association to parent ZI_DERMM_EQUIPMENT as _Equipment
    on $projection.EquipmentUUID =
       _Equipment.EquipmentUUID
{
  key maintenance_uuid as MaintenanceUUID,

      equipment_uuid    as EquipmentUUID,

      maintenance_id    as MaintenanceID,
      maintenance_type  as MaintenanceType,

      description       as Description,

      status            as Status,

      planned_date      as PlannedDate,

      started_at        as StartedAt,
      completed_at      as CompletedAt,

      technician        as Technician,

      created_by        as CreatedBy,
      created_at        as CreatedAt,
      last_changed_by   as LastChangedBy,
      last_changed_at   as LastChangedAt,
      maint_local_last_changed_at  as MaintLocalLastChangedAt,
     _Equipment
}
