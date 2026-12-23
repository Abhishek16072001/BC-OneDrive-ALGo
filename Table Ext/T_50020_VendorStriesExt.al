tableextension 50020 "Vendor StriesExt" extends Vendor
{
    fields
    {
        field(50000; "MSME Type"; Option)
        {
            Caption = 'MSME Type';
            OptionMembers = " ",Micro,Small,Medium;
            DataClassification = ToBeClassified;
        }
        field(50001; "MSME No."; Code[30])
        {
            Caption = 'MSME No.';
            DataClassification = ToBeClassified;
        }
    }
}
