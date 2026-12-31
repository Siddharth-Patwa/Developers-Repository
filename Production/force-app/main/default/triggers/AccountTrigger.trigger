trigger AccountTrigger on Account (after update)
{
    if(Trigger.isAfter && Trigger.isUpdate)
    {
        insertAccount.updateChildRecordsDynamic(
            Trigger.new,
            Trigger.oldMap
        );
    }
}