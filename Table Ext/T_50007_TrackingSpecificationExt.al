tableextension 50007 "Tracking Specification Ext" extends "Tracking Specification"
{
    fields
    {
        field(50000; "Manufacturing Date"; Date)
        {
            Caption = 'Manufacturing Date';
            DataClassification = ToBeClassified;
            trigger OnValidate()
            var

            begin
                if rec."Manufacturing Date" <> xRec."Manufacturing Date" then
                    UpdateExpirationDateForLot(Rec);
            end;
        }
        field(50001; "New Manufacturing Date"; Date)
        {
            Caption = 'New Manufacturing Date';
            DataClassification = ToBeClassified;

        }
    }
    procedure UpdateExpirationDateForLot(var TrackingSpecification: Record "Tracking Specification")
    var
        CurrTrackingSpec: Record "Tracking Specification";
        Reservation: Record "Reservation Entry";
    begin
        if TrackingSpecification."Lot No." = '' then
            exit;

        CurrTrackingSpec.Copy(TrackingSpecification);

        TrackingSpecification.SetFilter("Entry No.", '<>%1', TrackingSpecification."Entry No.");
        TrackingSpecification.SetRange("Item No.", TrackingSpecification."Item No.");
        TrackingSpecification.SetRange("Variant Code", TrackingSpecification."Variant Code");
        TrackingSpecification.SetRange("Lot No.", TrackingSpecification."Lot No.");
        TrackingSpecification.SetFilter("Manufacturing Date", '<>%1', TrackingSpecification."Manufacturing Date");
        TrackingSpecification.SetRange("Buffer Status", 0);
        TrackingSpecification.ModifyAll("Manufacturing Date", CurrTrackingSpec."Manufacturing Date");

        TrackingSpecification.Copy(CurrTrackingSpec);
        ///////////////////////////////////////
        // Reservation.SetFilter("Entry No.", '<>%1', TrackingSpecification."Entry No.");
        // Reservation.SetRange("Item No.", TrackingSpecification."Item No.");
        // Reservation.SetRange("Variant Code", TrackingSpecification."Variant Code");
        // Reservation.SetRange("Lot No.", TrackingSpecification."Lot No.");
        // Reservation.SetFilter("Manufacturing Date", '<>%1', TrackingSpecification."Manufacturing Date");
        // if Reservation.Findset() then;
        // Reservation.ModifyAll("Manufacturing Date", CurrTrackingSpec."Manufacturing Date");
        // Commit();
    end;
    
}
