page 50004 "Region Master List"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Administration;
    SourceTable = "Region Master";
    Caption = 'Region Master';

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Region Code"; Rec."Region Code")
                {
                    ApplicationArea = All;
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                }
                field("Zone Code"; Rec."Zone Code")
                {
                    ApplicationArea = All;
                }
            }
        }
    }
}