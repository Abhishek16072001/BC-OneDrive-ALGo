tableextension 50033 PurchaseInvLineExt extends "Purch. Inv. Line"
{
    fields
    {
        field(50000; "Product Business Line"; Text[100])
        {
            DataClassification = ToBeClassified;
        }
    }
}
