import axios from 'axios';

export interface LoginRequest {
    userid: string;
    password?: string;
}

export interface UserInfo {
    id: string;
    userid: string;
    nickname: string;
    isAdmin: boolean;
    vip: {
        expiryDate: string;
        plan: string;
        autoRenew: boolean;
        pointsMultiplier: number;
        active: boolean;
    };
}

export interface LoginResponse {
    code: number;
    message: string;
    data: {
        token: string;
        expire_at: string;
        user_info: UserInfo;
        admin_info: null | unknown;
    };
}

export const api = axios.create({
    // 默认走 Vite 代理（/api -> localhost:8090），可通过环境变量覆盖
    baseURL: import.meta.env.VITE_WEB_API_BASE_URL || '/api/v1/web',
    headers: {
        'Content-Type': 'application/json',
    },
    timeout: 10000,
});

// Request interceptor to add token
api.interceptors.request.use(
    (config) => {
        const token = localStorage.getItem('adminToken');
        if (token) {
            config.headers.Authorization = `Bearer ${token}`;
        }
        return config;
    },
    (error) => {
        return Promise.reject(error);
    }
);

// Response interceptor to handle errors
api.interceptors.response.use(
    (response) => response,
    (error) => {
        if (error.response?.status === 401) {
            // Clear token and optional redirect logic (handled by UI usually)
            localStorage.removeItem('adminToken');
            localStorage.removeItem('adminInfo');
            // window.location.href = '/admin'; // Optional: force redirect
        }
        return Promise.reject(error);
    }
);

export const loginAdmin = async (credentials: LoginRequest): Promise<LoginResponse> => {
    try {
        const response = await api.post<LoginResponse>('/users/login', credentials);
        return response.data;
    } catch (error) {
        if (axios.isAxiosError(error)) {
            // Handle Axios errors
            const message = error.response?.data?.message || error.message || 'Login failed';
            throw new Error(message);
        }
        throw error;
    }
};