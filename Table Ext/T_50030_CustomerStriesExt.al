tableextension 50030 "Customer StriesExt" extends Customer
{
    fields
    {
        field(50000; "Customer Classification"; Option)
        {
            OptionMembers = " ",Employee,Government,Intercompany,Private;
            DataClassification = ToBeClassified;
        }
        field(50001; "Customer Type"; Option)
        {
            OptionMembers = " ",Customer,Dealer;
            DataClassification = ToBeClassified;
        }
    }
}
