public with sharing class insertAccount 
{ 
    public static void check git ()
    {
        
    }
   public static void updateChildRecordsDynamic(List<Account> newAccounts, Map<Id, Account> oldMap)
{
    Set<Id> accountIds = new Set<Id>();

    List<String> fieldsToCheck = new List<String>{'Phone','Fax','BillingStreet','BillingCity','BillingState','BillingCountry',
        'ShippingStreet','ShippingCity','BillingPostalCode','ShippingState','ShippingPostalCode','ShippingCountry','Industry'};
        for(Account acc : newAccounts)
    {
        Account oldAcc = oldMap.get(acc.Id);

        for(String fieldName : fieldsToCheck)
        {
            if(acc.get(fieldName) != oldAcc.get(fieldName))
            {
                accountIds.add(acc.Id);
                break;
            }
        }
    }

    if(accountIds.isEmpty())
    {
        return;
    }

    List<Contact> contactsToUpdate = new List<Contact>();

    Map<Id, Account> accountMap = new Map<Id, Account>([SELECT Id,Phone,Fax,Industry,BillingStreet,BillingCity,
                   BillingState,BillingPostalCode,BillingCountry,ShippingStreet,ShippingCity,ShippingState,
                   ShippingPostalCode,ShippingCountry FROM Account WHERE Id IN :accountIds]);
for(Contact con :[SELECT Id,AccountId,Phone,Fax,Department,Billing_Address__c,Shipping_Address__c,ShippingCountry__c
                   FROM Contact WHERE AccountId IN :accountIds])
    {
        Account acc = accountMap.get(con.AccountId);

        if(acc == null)
        {
            continue;
        }

        con.Phone = acc.Phone;
        con.Fax = acc.Fax;
        con.Department = acc.Industry;

        // Billing Address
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

        // Shipping Address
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

        con.ShippingCountry__c = acc.ShippingCountry;

        contactsToUpdate.add(con);
    }

    if(!contactsToUpdate.isEmpty())
    {
        update contactsToUpdate;
    }
}

    //Approach 1: Dynamic Field Comparison (Recommended) but ,,, add ho ja rha hai isilye upar wala code final kar rha hun
       public static void updateChildRecordsDynamic1(List<Account> newAccounts, Map<Id, Account> oldMap) 
{
        Set<Id> accountIds = new Set<Id>();
        List<String> fieldsToCheck 
        = new List<String>{'Phone','Fax','BillingStreet','BillingCity','BillingState',
                                     'BillingCountry','ShippingStreet','ShippingCity',
                                     'BillingPostalCode','ShippingState','ShippingPostalCode','ShippingCountry','Industry'};
                                
        for(Account acc : newAccounts) 
        {

              Account oldAcc = oldMap.get(acc.Id);

             for(String fieldName : fieldsToCheck)
          {

            if(acc.get(fieldName) != oldAcc.get(fieldName)) 
            {
                accountIds.add(acc.Id);
                break;
            }
          }
        }

            if(accountIds.isEmpty()) 
            {
             return;
            }

    List<Contact> contactsToUpdate = new List<Contact>();

    Map<Id, Account> accountMap = new Map<Id, Account>(
        [SELECT Id,Phone,Fax,BillingStreet,BillingCity,BillingState,BillingPostalCode,BillingCountry,ShippingStreet,ShippingCity,ShippingState,
            ShippingPostalCode,ShippingCountry,industry FROM Account WHERE Id IN :accountIds]);

    for(Contact con : [SELECT Id, AccountId, Phone, Fax,Billing_Address__c,Shipping_Address__c,ShippingCountry__c,Department
                       FROM Contact WHERE AccountId IN :accountIds])
                       {

    Account acc = accountMap.get(con.AccountId);

    con.Phone = acc.Phone;
    con.Fax   = acc.Fax;
    con.Department =acc.Industry;

    con.Billing_Address__c =String.join(new List<String>{acc.BillingStreet,acc.BillingCity,acc.BillingState,
                                           acc.BillingPostalCode,acc.BillingCountry}, ', ');
    con.Shipping_Address__c = String.join(new List<String>{acc.ShippingStreet,acc.ShippingCity,
                                                           acc.ShippingState,acc.ShippingPostalCode,acc.ShippingCountry}, ', ');

        contactsToUpdate.add(con);
    }

    if(!contactsToUpdate.isEmpty()) {
        update contactsToUpdate;
    }
}

    //To get Account if any related and update child record as per the account manually compare fields
  public static void updateChildRecords(
        List<Account> newAccounts,
        Map<Id, Account> oldMap
    ) {

        Set<Id> accountIds = new Set<Id>();

        for(Account acc : newAccounts) {

            Account oldAcc = oldMap.get(acc.Id);

            if(acc.Phone != oldAcc.Phone ||
               acc.Fax != oldAcc.Fax ||
               acc.BillingStreet != oldAcc.BillingStreet ||
               acc.BillingCity != oldAcc.BillingCity ||
               acc.BillingState != oldAcc.BillingState ||
               acc.BillingPostalCode != oldAcc.BillingPostalCode ||
               acc.BillingCountry != oldAcc.BillingCountry ||
               acc.ShippingStreet != oldAcc.ShippingStreet ||
               acc.ShippingCity != oldAcc.ShippingCity ||
               acc.ShippingState != oldAcc.ShippingState ||
               acc.ShippingPostalCode != oldAcc.ShippingPostalCode ||
               acc.ShippingCountry != oldAcc.ShippingCountry) {

                accountIds.add(acc.Id);
            }
        }

        if(accountIds.isEmpty()) {
            return;
        }

        Map<Id, Account> accountMap = new Map<Id, Account>(
            [SELECT Id,
                    Phone,
                    Fax,
                    BillingStreet,
                    BillingCity,
                    BillingState,
                    BillingPostalCode,
                    BillingCountry,
                    ShippingStreet,
                    ShippingCity,
                    ShippingState,
                    ShippingPostalCode,
                    ShippingCountry
             FROM Account
             WHERE Id IN :accountIds]
        );

        List<Contact> contactsToUpdate = new List<Contact>();

        for(Contact con : [
            SELECT Id, AccountId,Phone,Fax, Billing_Address__c,Shipping_Address__c FROM Contact
            WHERE AccountId IN :accountIds]) 
            {
               Account acc = accountMap.get(con.AccountId);
               con.Phone = acc.Phone;
               con.Fax = acc.Fax;
               con.Billing_Address__c =
                                        acc.BillingStreet + ', ' +acc.BillingCity + ', ' + acc.BillingState + ', '  
                                       + acc.BillingPostalCode+ ', ' +acc.BillingCountry;
               con.Shipping_Address__c = 
                                        acc.ShippingStreet + ', ' + acc.ShippingCity + ', ' + acc.ShippingState + ', '  
                                      + acc.ShippingPostalCode + ', ' +acc.ShippingCountry;
               contactsToUpdate.add(con);
        }

        if(!contactsToUpdate.isEmpty()) {
            update contactsToUpdate;
        }
    }
/*public void GetAccountUpdateChaild()
{
   // Set<Id> accountIds = new Set<Id>();

    // Accounts having Contacts
    for(Contact con : [
        SELECT AccountId
        FROM Contact
        WHERE AccountId != null
    ])
    {
        accountIds.add(con.AccountId);
    }

    // Accounts having Opportunities
    for(Opportunity opp : [
        SELECT AccountId
        FROM Opportunity
        WHERE AccountId != null
    ])
    {
        accountIds.add(opp.AccountId);
    }

    // Accounts having Cases
    for(Case cs : [
        SELECT AccountId
        FROM Case
        WHERE AccountId != null
    ])
    {
        accountIds.add(cs.AccountId);
    }

    if(accountIds.isEmpty())
    {
        System.debug('No related records found.');
        return;
    }
    MAP<ID, account> AccMap=New MAP<ID, account>([select id, name, phone,fax,BillingAddress,ShippingAddress from account where ID=:accountIds ]);
    if(!AccMap.isempty())
    {
        for(account acc:AccMap.values())
        {
            system.debug('account record found ' +acc);
        }
    }
}*/

    // To get Account if any related child //
public void GetAllAssociatedContactsOPPSCasesInSet()
{
    Set<Id> accountIds = new Set<Id>();

    // Accounts having Contacts
    for(Contact con : [
        SELECT AccountId
        FROM Contact
        WHERE AccountId != null
    ])
    {
        accountIds.add(con.AccountId);
    }

    // Accounts having Opportunities
    for(Opportunity opp : [
        SELECT AccountId
        FROM Opportunity
        WHERE AccountId != null
    ])
    {
        accountIds.add(opp.AccountId);
    }

    // Accounts having Cases
    for(Case cs : [
        SELECT AccountId
        FROM Case
        WHERE AccountId != null
    ])
    {
        accountIds.add(cs.AccountId);
    }

    if(accountIds.isEmpty())
    {
        System.debug('No related records found.');
        return;
    }

    Map<Id, Account> mapAcc = new Map<Id, Account>(
    [
        SELECT Id,
               Name,
               Industry,
               Type,
               Phone,
               Rating,
               (SELECT Id, FirstName, LastName FROM Contacts),
               (SELECT Id, Name, StageName FROM Opportunities),
               (SELECT Id, CaseNumber, Status, Subject FROM Cases)
        FROM Account
        WHERE Id IN :accountIds
    ]);

    System.debug('Total Accounts Found : ' + mapAcc.size());

    for(Account acc : mapAcc.values())
    {
        System.debug('====================================');
        System.debug('Account Name : ' + acc.Name);
        System.debug('Account Id   : ' + acc.Id);

        // Contacts
        if(!acc.Contacts.isEmpty())
        {
            for(Contact con : acc.Contacts)
            {
                System.debug(
                    'Contact Name : ' +
                    con.FirstName + ' ' + con.LastName +
                    ' Contact Id : ' + con.Id
                );
            }
        }

        // Opportunities
        if(!acc.Opportunities.isEmpty())
        {
            for(Opportunity opp : acc.Opportunities)
            {
                System.debug(
                    'Opportunity Name : ' + opp.Name +
                    ' Opportunity Id : ' + opp.Id
                );

                System.debug(
                    'Stage Name : ' + opp.StageName
                );
            }
        }

        // Cases
        if(!acc.Cases.isEmpty())
        {
            for(Case cs : acc.Cases)
            {
                System.debug(
                    'Case Number : ' + cs.CaseNumber +
                    ' Case Id : ' + cs.Id
                );

                System.debug(
                    'Subject : ' + cs.Subject
                );
            }
        }
    }
}


// with below code we can get accounts if it is associated with contact and opportunity//
    public void GetAccountAssoiatedContactsOPPInMAP()
{
    Map<Id, Account> mapAcc = new Map<Id, Account>([
            SELECT Id, Name, Industry, Type, Phone, Rating,(select id,firstname,LastName from contacts),(select id,name,stagename from Opportunities),(select id, status,CaseNumber,Subject from cases) FROM Account
           where ID IN(select accountid from contact) and ID IN(select accountid from opportunity) ]);

    System.debug('Collection Size : ' + mapAcc.size());

    if(!mapAcc.isEmpty())
    {
        for(Account acc : mapAcc.values())
        {
            System.debug('Account Name is  : ' + acc.Name  + '   and Account id is :' +acc.ID);
            if (acc.Contacts !=null)
            {
                 for(Contact con : acc.Contacts)
              {
                System.debug('Contact Name : ' +
                             con.FirstName + ' ' + con.LastName + '  contact id is...' +con.ID);
              }
            }
           
            if(acc.Opportunities !=null)
            {
                 for(Opportunity opp : acc.Opportunities)
             {
                System.debug('Opportunity Name : ' + opp.Name + '  opp id is..' + opp.ID);
                System.debug('Opportunity Stage Name is : ' + opp.StageName);
             }
            }
            
           if(acc.Cases !=null)
           {
              for(Case cs : acc.Cases)
            {
                System.debug('Case Number : ' + cs.CaseNumber + '   case id is...' +cs.ID);
                System.debug('Subject : ' + cs.Subject);
            }
           }
            
        }
    }
    else
    {
        System.debug('No records found.');
    }
}

     public void GetAllAssoiatedContacts()
{
        List<account> lstacc=[select id,name, industry,type, phone,Rating,(select id,FirstName,lastname,accountid from contacts) from account where Id IN(select accountid from contact)];
        if(!lstacc.isEmpty())
    {
            System.debug('Account collection is not empty size is... ' +lstacc.size());
            for(account acc:lstacc)
            {
                System.debug('Account id is... ' +acc.Id);
                System.debug('Account Name is... ' +acc.Name);
                System.debug('Account Type is... ' +acc.type);
                System.debug('Account Rating is... ' +acc.Rating);
                System.debug('Account Phone is... ' +acc.phone);
                System.debug('Account Industry is... ' +acc.Industry);
                
                for(Contact con :acc.Contacts)
            {
                System.debug('Contact Id: ' + con.Id);
                System.debug('Contact Name: ' + con.FirstName + ' ' + con.LastName);
            }
    } 
            }
    else {
            System.debug('Associated Account record is not found'); 
         }
}

       // Get all unassociated contacts static query//*
    public void GetAllUnAssoiatedContacts()
       {
         string contactsQuery= 'select id, firstname,lastname from contact where accountid = null Order By lastname asc';
          list<contact> lstContact= Database.Query(contactsQuery);
          System.debug('Contact collection size is...' +lstContact.size());
           if(!lstContact.isempty())
               {
                       for(Contact con:lstContact)
                      {
                        System.debug('Contact list which are not associated with any Account...' +Con);
                       }
               }
       }

    //Get All Accounts Live and Deleted as well which is in recyclebin by using ALL ROWS


    public void GetAllAccountDeletedAndPresent()
    {
         Map<ID, Account> mapName = new Map<ID, Account>([select id, name, rating,industry,type,phone,CreatedBy.Name from account ALL ROWS]);
         System.debug('Account Collection size is....' +mapName.size());
         IF(!mapName.isEmpty())
         {
           for(Account acc:mapName.values())
           {
            System.debug('Account id is....' +acc);
             
           }
         }
    }//
    
    //MAP Collection understanding
   public void GetAccoutInMapToGetKeyValuses()
   {
         Map<ID, Account> mapName = new Map<ID, Account>();
         list<Account> lstAccounts=[select id,name,type,rating,industry,phone from Account ];
         system.debug('lstAccounts collection size is..' +lstAccounts.size());
        if(!lstAccounts.isEmpty())
        {
            for(account acc:lstAccounts)
            {
                mapName.put(acc.id, acc);
                system.debug('Account id is...' +acc.id);
                system.debug('Account Name is...' +acc.Name);
                system.debug('Account Rating is...' +acc.rating);
                system.debug('Account Industry is...' +acc.industry);
                system.debug('Account Phone is...' +acc.phone);
            }
        }

   }
// Dynamic Query//
   public void GetContactByAccountName(string AccountName)
   {
    if(AccountName !=null && AccountName !='')
{
    List<account> lstacc=[select id,name,industry,type from account where Name=:AccountName and RecordType.DeveloperName = 'Customer_Record_Type'];
     System.debug('Account record size is...' +lstacc.size());
     if (!lstacc.isEmpty()) 
 {
     id accountrecordid = lstacc.get(0).id;
     list<contact> con=[select id,firstname,lastname,accountid from contact where accountid=:accountrecordid];
     System.debug('Contact collection size is...' +con.size());
     system.debug('We cannot found any contact related with this account name');
     if(!con.isEmpty())
     {
        for(contact c:con)
        {
            system.debug('contact id is...' +c.id);
            system.debug('account id is...' +c.accountid);
        }
     }
  }
}
    
}  
    //Non-Parametrised Dynamic Query//
    public void GetAccountByNonParametrised()
    {
      List<account> lstacc=[select id,name,industry,type from account where industry='Banking'];
   System.debug('Account record size is...' +lstacc.size());
   if(!lstacc.isempty())
   {
    for(account acc:lstacc)
    {
        System.debug('Account industry is.....' +acc.industry);
    }
   }
    }
    //Parametrised Dynamic Query//

    public void GetAccountByParameters(string industryname)
 {
   List<account> lstacc=[select id,name,industry,type from account where industry=:industryname];
   System.debug('Account record size is...' +lstacc.size());
   if(!lstacc.isempty())
   {
    for(account acc:lstacc)
    {
        System.debug('Account industry is.....' +acc.industry);
    }
   }
 }
    public void DynamicRecordTypeByDeveloperName()
    {
     account acc=new Account();
     acc.Name = 'Sagar yahu';
     acc.Industry = 'Banking';
     acc.Rating = 'Hot';
     acc.type='other';
     acc.RecordTypeid=Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_Record_Type').getRecordTypeId();
    insert acc;
          if (acc.id !=null)
          {
          system.debug('account record inserted successfully account id is.....' +acc.id);
          system.debug('account record inserted successfully account  industry is.....' +acc.Industry);
          system.debug('account record inserted successfully account rating is.....' +acc.Rating);
          system.debug('account record inserted successfully account type is.....' +acc.type);
          system.debug('account record inserted successfully account type is.....' +acc.RecordTypeid);
          }
    }
        public void HardCodeRecordType()
{
 account acc=new Account();
         acc.Name = 'Sagar yahu';
          acc.Industry = 'Banking';
          acc.Rating = 'Hot';
          acc.type='other';
          acc.RecordTypeid='012aj00000FScjFAAT';
          insert acc;
          if (acc !=null)
          {
          system.debug('account record inserted successfully account id is.....' +acc.id);
          system.debug('account record inserted successfully account  industry is.....' +acc.Industry);
          system.debug('account record inserted successfully account rating is.....' +acc.Rating);
          system.debug('account record inserted successfully account type is.....' +acc.type);
          system.debug('account record inserted successfully account type is.....' +acc.RecordTypeid);
          }
        
}
    public void CreateAccountAndRelatedContact()
    {
        account acc=new Account();
         acc.Name = 'Sagar yahu';
          acc.Industry = 'Banking';
          acc.Rating = 'Hot';
          acc.type='other';
          insert acc;
          system.debug('account record inserted successfully account id is.....' +acc.id);
          system.debug('account record inserted successfully account  industry is.....' +acc.Industry);
          system.debug('account record inserted successfully account rating is.....' +acc.Rating);
          system.debug('account record inserted successfully account type is.....' +acc.type);
          if (acc !=null)
          {
            contact con= new contact();
            con.firstname= 'Account Related Contact';
            con.lastname='From Backend';
            con.accountid= acc.id;
            insert con;
            system.debug('contact record inserted successfully contact id is.....' +con.id);
            system.debug('contact record inserted successfully contact FirstName is.....' +con.firstname);
            system.debug('contact record inserted successfully contact lastname is.....' +con.lastname);
            system.debug('contact record inserted successfully accoutid  is.....' + con.accountid); 
            

          }
    }

    public void updateBulkAccounts() {

    List<Account> lstAccounts = [
        SELECT Id, Name, Industry, Rating, Type
        FROM Account
    ];

    if (!lstAccounts.isEmpty()) {

        for (Account acc : lstAccounts) {
            acc.Name = 'Updated from backend';
            acc.Industry = 'Communications';
            acc.Rating = 'Cold';
            acc.Type = 'Customer - Channel';
        }

        update lstAccounts;
        System.debug('Accounts Updated Successfully');
    }
}
    public void InsertBulkAccounts()
 {
    List<Account> listAccount = new List<Account>();
        for (integer i=0; i < 100; i++)
    {
      Account acc = new Account();
          acc.Name = 'Inserted ' + i +' By Apex';
          acc.Industry = 'Banking';
          acc.Rating = 'Hot';
          acc.type='other';
       listAccount.add(acc);

    }
    insert listAccount;
    if(!listAccount.isempty())
    {
        for(account a:listAccount)

        {
           system.debug('account inserted successfully account id is.... '  +a.id);
           system.debug('account inserted successfully account Industry is.... '  +a.Industry);
           system.debug('account inserted successfully account Rating is.... '  +a.Rating);
           system.debug('account inserted successfully account Type is.... '  +a.type);
        }
    }
 }
    public void insertAccounts() 
    
    {
     Account acc = new Account();
       acc.Name = 'Inserted By Apex2';
       acc.Industry = 'Banking';
       acc.Rating = 'Hot';
       insert acc;
       system.System.debug('Account inserted successfully account id is...' + acc.id);
       system.System.debug('Account inserted successfully account name is...' + acc.name);
    }
}