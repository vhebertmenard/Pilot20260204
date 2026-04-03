public class AttachmentToFileJob implements Queueable {

    private final Set<Id> attachmentIds;

    public AttachmentToFileJob(Set<Id> attachmentIds) {
        this.attachmentIds = attachmentIds;
    }

    public void execute(QueueableContext context) {
        // Query the body + metadata
        List<Attachment> atts = [
            SELECT Id, Name, Body, BodyLength, ParentId, ContentType
            FROM Attachment
            WHERE Id IN :attachmentIds
        ];

        List<ContentVersion> versionsToInsert = new List<ContentVersion>();

        for (Attachment a : atts) {
            // Defensive checks
            if (a.ParentId == null || a.Body == null || String.isBlank(a.Name)) continue;

            ContentVersion cv = new ContentVersion();
            cv.ContentLocation = 'S';                 // stored in Salesforce
            cv.Title = a.Name;                        // you can strip extension if desired
            cv.PathOnClient = a.Name;                 // required; include filename + extension
            cv.VersionData = a.Body;                  // Blob from Attachment
            cv.FirstPublishLocationId = a.ParentId;   // auto-creates ContentDocumentLink
            versionsToInsert.add(cv);
        }

        if (!versionsToInsert.isEmpty()) {
            insert versionsToInsert;
        }
    }
}