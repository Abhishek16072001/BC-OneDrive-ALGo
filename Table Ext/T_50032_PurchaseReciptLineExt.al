tableextension 50032 PurchaseReciptLineExt extends "Purch. Rcpt. Line"
{
    fields
    {
        field(50000; "Product Business Line"; Text[100])
        {
            DataClassification = ToBeClassified;
        }
    }
}
