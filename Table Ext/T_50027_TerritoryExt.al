tableextension 50027 TerritoryExt extends Territory
{

    fields
    {
        field(50000; "Region Code"; Code[20])
        {
            Caption = 'Region Code';
            DataClassification = ToBeClassified;
            TableRelation = "Region Master"."Region Code";
        }
    }

}
