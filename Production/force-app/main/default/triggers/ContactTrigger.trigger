trigger ContactTrigger on Contact (before insert, before update)
{
    Set<Id> accountIds = new Set<Id>();

    for(Contact con : Trigger.new)
    {
        if(con.AccountId != null)
        {
            accountIds.add(con.AccountId);
        }
    }

    if(accountIds.isEmpty())
    {
        return;
    }

    Map<Id, Account> accMap = new Map<Id, Account>([SELECT Id,Phone,Fax,Industry,BillingStreet,BillingCity,BillingState,
                  BillingPostalCode,BillingCountry,ShippingStreet,ShippingCity,ShippingState,ShippingPostalCode,ShippingCountry 
                  FROM Account WHERE Id IN :accountIds]);
      for(Contact con : Trigger.new)
    {
        Account acc = accMap.get(con.AccountId);
        if(acc == null)
        {
            continue;
        }
        con.Phone = acc.Phone;
        con.Fax = acc.Fax;
        con.Department = acc.Industry;
          
        /* Billing Address */
     List<String> billingParts = new List<String>();
        if(String.isNotBlank(acc.BillingStreet))
            billingParts.add(acc.BillingStreet);

        if(String.isNotBlank(acc.BillingCity))
            billingParts.add(acc.BillingCity);

        if(String.isNotBlank(acc.BillingState))
            billingParts.add(acc.BillingState);

        if(String.isNotBlank(acc.BillingPostalCode))
            billingParts.add(acc.BillingPostalCode);

        if(String.isNotBlank(acc.BillingCountry))
            billingParts.add(acc.BillingCountry);

        con.Billing_Address__c =
            String.join(billingParts, ', ');

        /* Shipping Address */

        List<String> shippingParts = new List<String>();

        if(String.isNotBlank(acc.ShippingStreet))
            shippingParts.add(acc.ShippingStreet);

        if(String.isNotBlank(acc.ShippingCity))
            shippingParts.add(acc.ShippingCity);

        if(String.isNotBlank(acc.ShippingState))
            shippingParts.add(acc.ShippingState);

        if(String.isNotBlank(acc.ShippingPostalCode))
            shippingParts.add(acc.ShippingPostalCode);

        if(String.isNotBlank(acc.ShippingCountry))
            shippingParts.add(acc.ShippingCountry);

        con.Shipping_Address__c =
            String.join(shippingParts, ', ');

        // Optional
        // Agar custom field hai to uncomment karo

        // con.ShippingCountry__c = acc.ShippingCountry;
    }
}