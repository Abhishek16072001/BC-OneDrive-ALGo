pageextension 50016 TerritoriesExt extends Territories
{
    layout
    {
        addafter(Name)
        {
            field("Region Code"; Rec."Region Code")
            {
                ApplicationArea = all;
            }
        }
    }
}
