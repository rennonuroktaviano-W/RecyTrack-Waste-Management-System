import type { Account, AdminState, AlertSetting } from "@/types/admin";

export type AdminAction =
  | { type: "verifyResident"; id: string }
  | { type: "toggleDay"; area: string; day: number }
  | { type: "remind"; residentId: string }
  | { type: "confirmCash"; residentId: string }
  | { type: "sendMessage"; residentId: string; text: string }
  | { type: "readNotice"; id: string }
  | { type: "readAllNotices" }
  | { type: "toggleAlert"; alert: AlertSetting }
  | { type: "saveAccount"; account: Account }
  | { type: "reset"; state: AdminState };

export function adminReducer(
  state: AdminState,
  action: AdminAction,
): AdminState {
  switch (action.type) {
    case "verifyResident":
      return {
        ...state,
        residents: state.residents.map((resident) =>
          resident.id === action.id ? { ...resident, verified: true } : resident,
        ),
      };
    case "toggleDay":
      return {
        ...state,
        schedules: state.schedules.map((schedule) =>
          schedule.area === action.area
            ? {
                ...schedule,
                days: schedule.days.map((on, day) =>
                  day === action.day ? !on : on,
                ),
              }
            : schedule,
        ),
      };
    case "remind":
      return {
        ...state,
        bills: state.bills.map((bill) =>
          bill.residentId === action.residentId && bill.status === "late"
            ? { ...bill, reminded: true }
            : bill,
        ),
      };
    case "confirmCash":
      return {
        ...state,
        bills: state.bills.map((bill) =>
          bill.residentId === action.residentId && bill.status === "cash"
            ? { ...bill, status: "paid" }
            : bill,
        ),
      };
    case "sendMessage": {
      const text = action.text.trim();
      if (!text) return state;
      const thread = state.messages[action.residentId] ?? [];
      return {
        ...state,
        messages: {
          ...state.messages,
          [action.residentId]: [...thread, { from: "admin", text }],
        },
      };
    }
    case "readNotice":
      return {
        ...state,
        notices: state.notices.map((notice) =>
          notice.id === action.id ? { ...notice, read: true } : notice,
        ),
      };
    case "readAllNotices":
      return {
        ...state,
        notices: state.notices.map((notice) => ({ ...notice, read: true })),
      };
    case "toggleAlert":
      return {
        ...state,
        alerts: {
          ...state.alerts,
          [action.alert]: !state.alerts[action.alert],
        },
      };
    case "saveAccount":
      return { ...state, account: action.account };
    case "reset":
      return action.state;
  }
}

export function countStops(state: AdminState) {
  const count = { done: 0, pending: 0, problem: 0 };
  for (const stop of state.stops) count[stop.status] += 1;
  return count;
}
