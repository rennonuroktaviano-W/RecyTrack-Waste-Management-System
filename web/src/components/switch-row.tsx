interface SwitchRowProps {
  label: string;
  checked: boolean;
  onChange: () => void;
}

export function SwitchRow({ label, checked, onChange }: SwitchRowProps) {
  return (
    <label className="switch-row">
      {label}
      <input
        type="checkbox"
        role="switch"
        checked={checked}
        onChange={onChange}
      />
    </label>
  );
}
