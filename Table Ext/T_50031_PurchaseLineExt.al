tableextension 50031 PurchaseLineExt extends "Purchase Line"
{
    fields
    {
        field(50000; "Product Business Line"; Text[100])
        {
            DataClassification = ToBeClassified;
        }
    }
}
