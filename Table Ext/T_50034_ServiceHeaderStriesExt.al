tableextension 50034 "Service Header StriesExt" extends "Service Header"
{

    fields
    {
        modify("Salesperson Code")
        {

            trigger OnAfterValidate()
            var
                Salesperson: Record "Salesperson/Purchaser";
            begin
                if Salesperson.Get(rec."Salesperson Code") then begin
                    rec."NSM Code" := Salesperson."NSM Code";
                    rec."RSM Code" := Salesperson."RSM Code";
                    rec."Zone Code" := Salesperson."Zone Code";
                    rec."Region Code" := Salesperson."Region Code";
                    rec."Territory Code" := Salesperson."Territory Code";
                    // rec.Modify();
                end else begin
                    rec."NSM Code" := '';
                    rec."RSM Code" := '';
                    rec."Zone Code" := '';
                    rec."Region Code" := '';
                    rec."Territory Code" := '';
                    rec.Modify();
                end;
            end;

        }
        field(50001; "NSM Code"; Code[20])
        {
            Caption = 'NSM Code';
            DataClassification = ToBeClassified;
            TableRelation = "Salesperson/Purchaser".Code;
            Editable = false;
        }
        field(50002; "RSM Code"; Code[20])
        {
            Caption = 'RSM Code';
            DataClassification = ToBeClassified;
            TableRelation = "Salesperson/Purchaser".Code;
            Editable = false;

        }
        field(50004; "Zone Code"; Code[20])
        {
            Caption = 'Zone Code';
            DataClassification = ToBeClassified;
            TableRelation = "Zone Master"."Zone Code";
            Editable = false;


        }
        field(50005; "Region Code"; Code[20])
        {
            Caption = 'Region Code';
            DataClassification = ToBeClassified;
            Editable = false;
            TableRelation = if ("Zone Code" = filter(<> '')) "Region Master"."Region Code" where("Zone Code" = field("Zone Code"))
            else
            "Region Master"."Region Code";
        }
        field(50006; "Territory Code"; Code[20])
        {
            Caption = 'Territory Code';
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(50007; "Service Order Types"; Option)
        {
            Caption = 'Order Type';
            DataClassification = ToBeClassified;
            OptionMembers = " ","India Service Charges Order","India Service Parts Order";
        }
        field(50008; "Return Order Type"; Option)
        {
            Caption = 'Return Order Type';
            DataClassification = ToBeClassified;
            OptionMembers = " ","India Return/Credit Order","India Credit Only Order","India Return Only Order";
            OptionCaption = ' ,India Return/Credit Order,India Credit Only Order,India Return Only Order';
        }
        field(50009; "Customer Classification"; Option)
        {
            OptionMembers = " ",Employee,Government,Intercompany,Private;
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(50010; "Customer Type"; Option)
        {
            OptionMembers = " ",Customer,Dealer;
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(50011; "Resource"; Code[20])
        {
            DataClassification = ToBeClassified;
            TableRelation = Resource."No.";
            trigger OnValidate()
            var
                Resource: Record Resource;
            begin
                if Resource.Get(rec.Resource) then begin
                    rec."NSM Code" := Resource."NSM Code";
                    rec."RSM Code" := Resource."RSM Code";
                    rec."Zone Code" := Resource."Zone Code";
                    rec."Region Code" := Resource."Region Code";
                    rec."Territory Code" := Resource."Territory Code";

                end;
            end;
        }
        field(50012; "Call Received"; DateTime)
        {
            Caption = 'Call Received';
            DataClassification = ToBeClassified;
        }
        field(50013; "Call Attended"; DateTime)
        {
            Caption = 'Call Attended';
            DataClassification = ToBeClassified;
        }
        field(50014; "Call Completed"; DateTime)
        {
            Caption = 'Call Completed';
            DataClassification = ToBeClassified;
        }
        field(50015; "Owner Engineer Travel Start"; DateTime)
        {
            DataClassification = ToBeClassified;

        }
        field(50016; "Owner Engineer Call Start"; DateTime)
        {
            Caption = 'Owner Engineer Call Start';
            DataClassification = ToBeClassified;
        }
        field(50017; "Owner Engineer Call Pause Start"; DateTime)
        {
            Caption = 'Owner Engineer Call Pause Start';
            DataClassification = ToBeClassified;
        }
        field(50018; "Owner Engineer Call Pause End"; DateTime)
        {
            Caption = 'Owner Engineer Call Pause End';
            DataClassification = ToBeClassified;
        }
        field(50019; "Owner Engineer Call End"; DateTime)
        {
            Caption = 'Owner Engineer Call End';
            DataClassification = ToBeClassified;
        }
        field(50020; "Owner Engineer Travel End"; DateTime)
        {
            Caption = 'Owner Engineer Travel End';
            DataClassification = ToBeClassified;
        }
        field(50021; "Support Engineer Travel Start"; DateTime)
        {
            Caption = 'Support Engineer Travel Start';
            DataClassification = ToBeClassified;
        }
        field(50022; "Support Engineer Call Start"; DateTime)
        {
            Caption = 'Support Engineer Call Start';
            DataClassification = ToBeClassified;
        }
        field(50023; "Support Engineer Call Pause Start"; DateTime)
        {
            Caption = 'Support Engineer Call Pause Start';
            DataClassification = ToBeClassified;
        }
        field(50024; "Support Engineer Call Pause End"; DateTime)
        {
            Caption = 'Support Engineer Call Pause End';
            DataClassification = ToBeClassified;
        }
        field(50025; "Support Engineer Call End"; DateTime)
        {
            Caption = 'Support Engineer Call End';
            DataClassification = ToBeClassified;
        }
        field(50026; "Support Engineer Travel End"; DateTime)
        {
            Caption = 'Support Engineer Travel End';
            DataClassification = ToBeClassified;
        }
        field(50027; "Application Training"; Boolean)
        {
            Caption = 'Application Training';
            DataClassification = ToBeClassified;
        }
        field(50028; "Breakdown AMC"; Boolean)
        {
            Caption = 'Breakdown AMC';
            DataClassification = ToBeClassified;
        }
        field(50029; "Breakdown CMC"; Boolean)
        {
            Caption = 'Breakdown CMC';
            DataClassification = ToBeClassified;
        }
        field(50030; "Breakdown FOC"; Boolean)
        {
            Caption = 'Breakdown FOC';
            DataClassification = ToBeClassified;
        }
        field(50031; "Breakdown Paid Service"; Boolean)
        {
            Caption = 'Breakdown Paid Service';
            DataClassification = ToBeClassified;
        }
        field(50032; "Breakdown Warranty"; Boolean)
        {
            Caption = 'Breakdown Warranty';
            DataClassification = ToBeClassified;
        }
        field(50033; Calibration; Boolean)
        {
            Caption = 'Calibration';
            DataClassification = ToBeClassified;
        }
        field(50034; "Demo Sales"; Boolean)
        {
            Caption = 'Demo Sales';
            DataClassification = ToBeClassified;
        }
        field(50035; Dismantling; Boolean)
        {
            Caption = 'Dismantling';
            DataClassification = ToBeClassified;
        }
        field(50036; Installation; Boolean)
        {
            Caption = 'Installation';
            DataClassification = ToBeClassified;
        }
        field(50037; "Negotiation Meeting"; Boolean)
        {
            Caption = 'Negotiation Meeting';
            DataClassification = ToBeClassified;
        }
        field(50038; "Operator Training"; Boolean)
        {
            Caption = 'Operator Training';
            DataClassification = ToBeClassified;
        }
        field(50039; "Payment Follow-up"; Boolean)
        {
            Caption = 'Payment Follow-up';
            DataClassification = ToBeClassified;
        }
        field(50040; "PIR Meeting"; Boolean)
        {
            Caption = 'PIR Meeting';
            DataClassification = ToBeClassified;
        }
        field(50041; Open; Boolean)
        {
            Caption = 'Open';
            DataClassification = ToBeClassified;
        }
        field(50042; "Equipment Not Available"; Boolean)
        {
            Caption = 'Equipment Not Available';
            DataClassification = ToBeClassified;
        }
        field(50043; "Equipment Not Delivered at Site"; Boolean)
        {
            Caption = 'Equipment Not Delivered at site';
            DataClassification = ToBeClassified;
        }
        field(50044; "Equipment Short Shipped"; Boolean)
        {
            Caption = 'Equipment Short Shipped';
            DataClassification = ToBeClassified;
        }
        field(50045; "Open Call greater than 48 hrs."; Boolean)
        {
            Caption = 'Open Call greater than 48 hrs.';
            DataClassification = ToBeClassified;
        }
        field(50046; "Pending for PO"; Boolean)
        {
            Caption = 'Pending for PO';
            DataClassification = ToBeClassified;
        }
        field(50047; "Pending for Spares"; Boolean)
        {
            Caption = 'Pending for Spares';
            DataClassification = ToBeClassified;
        }
        field(50048; "Pending for Technical Support"; Boolean)
        {
            Caption = 'Pending for Technical Support';
            DataClassification = ToBeClassified;
        }
        field(50049; Reopen; Boolean)
        {
            Caption = 'Reopen';
            DataClassification = ToBeClassified;
        }
        field(50050; "Site Not Ready"; Boolean)
        {
            Caption = 'Site Not Ready';
            DataClassification = ToBeClassified;
        }
        field(50051; "Visit Pending"; Boolean)
        {
            Caption = 'Visit Pending';
            DataClassification = ToBeClassified;
        }
        field(50052; Closed; Boolean)
        {
            Caption = 'Closed';
            DataClassification = ToBeClassified;
        }
        field(50053; "Customer's Comments"; Text[250])
        {
            Caption = 'Customer''s Comments';
            DataClassification = ToBeClassified;
        }
        field(50054; "Engineer's Comments"; Text[250])
        {
            Caption = 'Engineer''s Comments';
            DataClassification = ToBeClassified;
        }
        field(50055; "Service Charge Type"; Option)
        {
            Caption = 'Chargeable/Loan/Warranty/CMC';
            DataClassification = ToBeClassified;
            OptionMembers = " ",Chargeable,Loan,Warranty,CMC;
            OptionCaption = ' ,Chargeable,Loan,Warranty,CMC';
        }
        field(50056; "Actual Status"; Option)
        {
            Caption = 'Actual Status';
            OptionMembers = " ",Expired,"In AMC","In CMC","In Warranty";
            OptionCaption = ' ,Expired,In AMC,In CMC,In Warranty';
            DataClassification = ToBeClassified;
        }


    }
}
