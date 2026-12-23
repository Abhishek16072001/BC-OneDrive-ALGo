page 50001 "Terms & Conditions Card"
{
    ApplicationArea = All;
    Caption = 'Terms & Conditions Card';
    PageType = Card;
    SourceTable = "Terms & Conditions Master";
    SourceTableView = where("Line No."=const(0));

    // UsageCategory = Administration;
    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';

                field("Code"; Rec."Code")
                {
                    ToolTip = 'Specifies the value of the Code field.', Comment = '%';
                }
            // field(Description; Rec.Description)
            // {
            //     ToolTip = 'Specifies the value of the Description field.', Comment = '%';
            // }
            }
            part(termscondition; "Terms & Conditions Master")
            {
                ApplicationArea = all;
                SubPageLink = Code=field(Code);
            }
        }
    }
}
