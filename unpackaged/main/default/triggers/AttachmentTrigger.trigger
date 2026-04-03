trigger AttachmentTrigger on Attachment (after insert) {

    String faxPrefix = 'a05';

    Set<Id> faxAttachmentIds = new Set<Id>();
    System.debug('AttachmentTrigger');
    for (Attachment a : Trigger.new) {
        //if (a.ParentId != null && String.valueOf(a.ParentId).startsWith(faxPrefix)) {
            System.debug('a.ParentId: ' + a.ParentId);
            faxAttachmentIds.add(a.Id);
        //}
    }

    if (!faxAttachmentIds.isEmpty()) {
        System.debug('faxAttachmentIds: ' + faxAttachmentIds);
        new AttachmentToFileJob(faxAttachmentIds).execute(null);
        //System.enqueueJob(new AttachmentToFileJob(faxAttachmentIds));
    }
}