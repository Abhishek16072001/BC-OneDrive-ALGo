page 50003 "Zone Master List"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Administration;
    SourceTable = "Zone Master";
    Caption = 'Zone Master';

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Zone Code"; Rec."Zone Code")
                {
                    ApplicationArea = All;
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                }
            }
        }
    }
}