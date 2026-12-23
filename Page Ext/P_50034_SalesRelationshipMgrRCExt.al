pageextension 50034 "Sales&RelationshipMgrRCExt" extends "Sales & Relationship Mgr. Act."
{
    layout
    {
        addafter("Open Opportunities")
        {
            field("Open Opportunities_"; Rec."Open Opportunities_")
            {
                ApplicationArea = RelationshipMgmt;
                DrillDownPageID = "Opportunity List";
            }
            field("Opportunities Due in 7 Days_"; Rec."Opportunities Due in 7 Days_")
            {
                ApplicationArea = RelationshipMgmt;
                DrillDownPageID = "Opportunity Entries";
                Style = Favorable;
                StyleExpr = true;
            }
            field("Overdue Opportunities_"; Rec."Overdue Opportunities_")
            {
                ApplicationArea = RelationshipMgmt;
                DrillDownPageID = "Opportunity Entries";
                Style = Unfavorable;
                StyleExpr = true;
            }
            field("Closed Opportunities_"; Rec."Closed Opportunities_")
            {
                ApplicationArea = RelationshipMgmt;
                DrillDownPageID = "Opportunity List";
            }

        }
        addafter(Opportunities)
        {
            cuegroup("Opportunity Stage")
            {
                field(Approach; Rec.Approach)
                {
                    ApplicationArea = RelationshipMgmt;
                    DrillDownPageID = "Opportunity List";
                }
                field(Interview; Rec.Interview)
                {
                    ApplicationArea = RelationshipMgmt;
                    DrillDownPageID = "Opportunity List";
                }
                field(Demonstrate; Rec.Demonstrate)
                {
                    ApplicationArea = RelationshipMgmt;
                    DrillDownPageID = "Opportunity List";
                }
                field("Val-I-date"; Rec."Val-I-date")
                {
                    ApplicationArea = RelationshipMgmt;
                    DrillDownPageID = "Opportunity List";
                }
                field(Negotiate; Rec.Negotiate)
                {
                    ApplicationArea = RelationshipMgmt;
                    DrillDownPageID = "Opportunity List";
                }
            }
        }
        modify("Open Opportunities")
        {
            Visible = false;
        }
        modify("Opportunities Due in 7 Days")
        {
            Visible = false;
        }
        modify("Overdue Opportunities")
        {
            Visible = false;
        }
        modify("Closed Opportunities")
        {
            Visible = false;
        }
    }
    trigger OnOpenPage()
    var
        UserSetup: Record "User Setup";
    begin
        if UserSetup.Get(UserId) then
            // if UserSetup."Salespers./Purch. Code" <> '' then
                Rec.SetRange("Salesperson Filter", UserSetup."Salespers./Purch. Code");
    end;

}
