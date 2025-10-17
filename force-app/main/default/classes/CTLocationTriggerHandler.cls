public with sharing class CTLocationTriggerHandler {
  public static void beforeInsert(List<Location__c> newRecords) {
    for (Location__c location : newRecords) {
      location.Status__c = 'Green';
    }
  }

  public static void beforeUpdate(
    List<Location__c> newRecords,
    Map<Id, Location__c> oldRecordMap
  ) {
    for (Location__c location : newRecords) {
      if (location.Status__c != oldRecordMap.get(location.Id).Status__c) {
        location.Status_Update_Date__c = Date.today();
      }
    }
  }

  public static void afterUpdate(
    List<Location__c> newRecords,
    Map<Id, Location__c> oldRecordMap
  ) {
    Set<Id> statusChange = new Set<Id>();
    for (Location__c location : newRecords) {
      if (
        location.Status__c == 'Red' &&
        oldRecordMap.get(location.Id).Status__c != 'Red'
      ) {
        statusChange.add(location.Id);
      }
    }

    List<Location_Tracing__c> locationTraces = CTLocationTracingController.getLocationByLocationIds(
      statusChange
    );
    // Set<Id> personIds = new Set<Id>();
    // for (Location_Tracing__c traces : locationTraces) {
    //   personIds.add(traces.Person__c);
    // }

    // List<Person__c> personToUpdate = new List<Person__c>();
    // for (Id pId : personIds) {
    //   personToUpdate.add(new Person__c(Id = pId, Health_Status__c = 'Yellow'));
    // }
    Map<Id, Person__c> personToUpdate = new Map<Id, Person__c>();
    for (Location_Tracing__c trace : locationTraces) {
      if (!personToUpdate.containsKey(trace.Person__c)) {
        personToUpdate.put(
          trace.Person__c,
          new Person__c(Id = trace.Person__c, Health_Status__c = 'Yellow')
        );
      }
    }

    if (personToUpdate.size() > 0) {
      update personToUpdate.values();
    }
  }
}
