tableextension 50044 "Service Order Allocation Ext" extends "Service Order Allocation"
{
    fields
    {
        modify("Resource No.")
        {
            trigger OnAfterValidate()
            var
                ServiceHeader: Record "Service Header";
            begin
                ServiceHeader.Reset();
                ServiceHeader.SetRange("No.", rec."Document No.");
                if ServiceHeader.FindFirst() then begin
                    ServiceHeader.Validate(Resource, rec."Resource No.");
                    ServiceHeader.Modify();
                end;
            end;
        }
    }
}
