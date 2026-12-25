import { Illustration } from "./illustration";

interface StatusScreenProps {
  message: string;
  action?: string;
  onAction?: () => void;
}

export function StatusScreen({ message, action, onAction }: StatusScreenProps) {
  return (
    <div className="status-screen" data-loading={!action}>
      <Illustration name="truck" width={180} />
      <p role="status">{message}</p>
      {action && (
        <button type="button" className="button" onClick={onAction}>
          {action}
        </button>
      )}
    </div>
  );
}
