tableextension 50046 ServiceItemExt extends "Service Item"
{
    fields
    {
        field(50000; "Actual Status"; Option)
        {
            Caption = 'Actual Status';
            OptionMembers = " ",Expired,"In AMC","In CMC","In Warranty";
            OptionCaption = ' ,Expired,In AMC,In CMC,In Warranty';
            DataClassification = ToBeClassified;
        }
    }
}
